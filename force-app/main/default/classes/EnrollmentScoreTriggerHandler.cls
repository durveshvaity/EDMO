public class EnrollmentScoreTriggerHandler {

    public static void handleAfterInsert(
        List<Enrollment_Score__c> newScores
    ) {

        Map<Id, Enrollment_Score__c> latestByContact =
            new Map<Id, Enrollment_Score__c>();

        for (Enrollment_Score__c score : newScores) {

            if (!latestByContact.containsKey(score.Contact__c)) {

                latestByContact.put(
                    score.Contact__c,
                    score
                );

            } else {

                Enrollment_Score__c existing = latestByContact.get(score.Contact__c);

                if (score.Scored_At__c > existing.Scored_At__c) {

                    latestByContact.put( score.Contact__c, score);
                }
            }
        }

        List<Contact> contactsToUpdate =
            new List<Contact>();

        for (Id contactId : latestByContact.keySet()) {

            Enrollment_Score__c score =
                latestByContact.get(contactId);

            String priority;

            if (score.Score__c >= 75) {
                priority = 'Hot';

            } else if (score.Score__c >= 40) {
                priority = 'Warm';

            } else {
                priority = 'Cold';
            }

            contactsToUpdate.add(
                new Contact(
                    Id = contactId,
                    Enrollment_Priority__c = priority
                )
            );
        }

        update contactsToUpdate;
    }
}