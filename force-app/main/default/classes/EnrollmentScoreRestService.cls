@RestResource(urlMapping='/enrollment-scores/*')
global with sharing class EnrollmentScoreRestService {

    global class ScoreRequest {
        public List<ScorePayload> scores;
    }

    global class ScorePayload {
        public String contactEmail;
        public Integer score;
        public String recommendedAction;
        public String sourceSystem;
        public Datetime scoredAt;
    }

    global class ScoreResult {
        public String email;
        public Boolean success;
        public String message;
        public Id enrollmentScoreId;

        public ScoreResult(String email, Boolean success,
            String message, Id enrollmentScoreId) {

            this.email = email;
            this.success = success;
            this.message = message;
            this.enrollmentScoreId = enrollmentScoreId;
        }
    }

    @HttpPost
    global static List<ScoreResult> receiveScores() {

        RestRequest req = RestContext.request;

        ScoreRequest requestData =
            (ScoreRequest) JSON.deserialize(
                req.requestBody.toString(),
                ScoreRequest.class
            );

        List<ScoreResult> results = new List<ScoreResult>();

        Set<String> emails = new Set<String>();

        for (ScorePayload p : requestData.scores) {
            emails.add(p.contactEmail.toLowerCase());
        }

        Map<String, Contact> contactsByEmail =
            new Map<String, Contact>();

        for (Contact c : [
            SELECT Id, Email
            FROM Contact
            WHERE Email IN :emails
        ]) {
            contactsByEmail.put(
                c.Email.toLowerCase(),
                c
            );
        }

        List<Enrollment_Score__c> recordsToInsert =
            new List<Enrollment_Score__c>();

        List<ScorePayload> validPayloads =
            new List<ScorePayload>();

        for (ScorePayload payload : requestData.scores) {

            Contact con =
                contactsByEmail.get(
                    payload.contactEmail.toLowerCase()
                );

            if (con == null) {

                results.add(
                    new ScoreResult(
                        payload.contactEmail,
                        false,
                        'Contact not found',
                        null
                    )
                );

                continue;
            }

            recordsToInsert.add(
                new Enrollment_Score__c(
                    Contact__c = con.Id,
                    Score__c = payload.score,
                    Recommended_Action__c =
                        payload.recommendedAction,
                    Source_System__c =
                        payload.sourceSystem,
                    Scored_At__c =
                        payload.scoredAt
                )
            );

            validPayloads.add(payload);
        }

        Database.SaveResult[] saveResults =
            Database.insert(recordsToInsert, false);

        Integer i = 0;

        for (Database.SaveResult sr : saveResults) {

            if (sr.isSuccess()) {

                results.add(
                    new ScoreResult(
                        validPayloads[i].contactEmail,
                        true,
                        'Created',
                        sr.getId()
                    )
                );

            } else {

                results.add(
                    new ScoreResult(
                        validPayloads[i].contactEmail,
                        false,
                        sr.getErrors()[0].getMessage(),
                        null
                    )
                );
            }

            i++;
        }

        return results;
    }
}