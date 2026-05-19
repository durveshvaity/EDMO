public with sharing class EnrollmentScoreController {

    public class ScoreWrapper {

        @AuraEnabled public Integer score;
        @AuraEnabled public String recommendedAction;
        @AuraEnabled public String sourceSystem;
        @AuraEnabled public Datetime scoredAt;
        @AuraEnabled public String priority;
    }

    @AuraEnabled(cacheable=true)
    public static ScoreWrapper getLatestScore(
        Id contactId
    ) {

        if (!Schema.sObjectType.Enrollment_Score__c.isAccessible()) {

            throw new AuraHandledException(
                'No access'
            );
        }

        Enrollment_Score__c latest = [

            SELECT
                Score__c,
                Recommended_Action__c,
                Source_System__c,
                Scored_At__c

            FROM Enrollment_Score__c

            WHERE Contact__c = :contactId

            ORDER BY Scored_At__c DESC

            LIMIT 1
        ];

        if (latest == null) {
            return null;
        }

        ScoreWrapper w = new ScoreWrapper();

        w.score = Integer.valueOf(latest.Score__c);
        w.recommendedAction =
            latest.Recommended_Action__c;
        w.sourceSystem =
            latest.Source_System__c;
        w.scoredAt =
            latest.Scored_At__c;

        if (w.score >= 75) {
            w.priority = 'Hot';

        } else if (w.score >= 40) {
            w.priority = 'Warm';

        } else {
            w.priority = 'Cold';
        }

        return w;
    }
}