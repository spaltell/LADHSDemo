public with sharing class OpportunityCalendarController {

    @AuraEnabled
    public static Opportunity getOpportunity(Id opportunityId) {
        return [
            SELECT Name, AccountId, Number_of_People__c
            FROM Opportunity
            WHERE Id = :opportunityId
            LIMIT 1
        ];
    }
}