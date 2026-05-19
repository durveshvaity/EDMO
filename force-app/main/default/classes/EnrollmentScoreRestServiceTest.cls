@IsTest
private class EnrollmentScoreRestServiceTest {

    @TestSetup
    static void setupData() {

        List<Contact> contacts = new List<Contact>();

        for (Integer i = 0; i < 6; i++) {

            contacts.add(new Contact(
                LastName = 'Test ' + i,
                Email = 'test' + i + '@example.com'
            ));
        }

        insert contacts;
    }

    @IsTest
    static void testPositiveCase() {

        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestURI = '/services/apexrest/enrollment-scores/';
        req.httpMethod = 'POST';

        req.requestBody = Blob.valueOf(
            '{"scores":[{"contactEmail":"test0@example.com",' +
            '"score":85,' +
            '"recommendedAction":"Schedule Call",' +
            '"sourceSystem":"EDMO Bot v2",' +
            '"scoredAt":"2026-03-10T10:30:00Z"}]}'
        );

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();

        List<EnrollmentScoreRestService.ScoreResult> results =
            EnrollmentScoreRestService.receiveScores();

        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals(true, results[0].success);

        List<Enrollment_Score__c> scores = [
            SELECT Id, Score__c
            FROM Enrollment_Score__c
        ];

        System.assertEquals(1, scores.size());
        System.assertEquals(85, scores[0].Score__c);
    }

    @IsTest
    static void testEmailNotFound() {

        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestURI = '/services/apexrest/enrollment-scores/';
        req.httpMethod = 'POST';

        req.requestBody = Blob.valueOf(
            '{"scores":[{"contactEmail":"missing@example.com",' +
            '"score":50,' +
            '"recommendedAction":"Send Info Pack",' +
            '"sourceSystem":"EDMO Bot v2",' +
            '"scoredAt":"2026-03-10T10:30:00Z"}]}'
        );

        RestContext.request = req;
        RestContext.response = res;

        List<EnrollmentScoreRestService.ScoreResult> results =
            EnrollmentScoreRestService.receiveScores();

        System.assertEquals(false, results[0].success);
        System.assertEquals('Contact not found', results[0].message);
    }

    @IsTest
    static void testBulkCase() {

        List<String> payloads = new List<String>();

        for (Integer i = 0; i < 5; i++) {

            payloads.add(
                '{"contactEmail":"test' + i + '@example.com",' +
                '"score":' + (50 + i) + ',' +
                '"recommendedAction":"Assign Counselor",' +
                '"sourceSystem":"EDMO Bot v2",' +
                '"scoredAt":"2026-03-10T10:30:00Z"}'
            );
        }

        String body =
            '{"scores":[' + String.join(payloads, ',') + ']}';

        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestURI = '/services/apexrest/enrollment-scores/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf(body);

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();

        List<EnrollmentScoreRestService.ScoreResult> results =
            EnrollmentScoreRestService.receiveScores();

        Test.stopTest();

        System.assertEquals(5, results.size());

        Integer successCount = 0;

        for (EnrollmentScoreRestService.ScoreResult r : results) {
            if (r.success) {
                successCount++;
            }
        }

        System.assertEquals(5, successCount);
    }

    @IsTest
    static void testTriggerPriorityUpdate() {

        Contact c = [
            SELECT Id
            FROM Contact
            WHERE Email = 'test1@example.com'
            LIMIT 1
        ];

        insert new Enrollment_Score__c(
            Contact__c = c.Id,
            Score__c = 90,
            Recommended_Action__c = 'Schedule Call',
            Source_System__c = 'EDMO Bot v2',
            Scored_At__c = System.now()
        );

        Contact updated = [
            SELECT Enrollment_Priority__c
            FROM Contact
            WHERE Id = :c.Id
        ];

        System.assertEquals(
            'Hot',
            updated.Enrollment_Priority__c
        );
    }
}