public with sharing class resetSubscriptionMgmt {

    @AuraEnabled
    public static void run() {
        Database.update([SELECT ID FROM Subscription25__Administration_Product__c]);
        Database.update([SELECT ID FROM Subscription25__Debtor_Number__c ]);
        Database.update([SELECT ID FROM Subscription25__Creditor_Number__c ]);
        Database.update([SELECT ID FROM Subscription25__VAT_Code__c ]);
        Database.update([SELECT ID FROM Subscription25__Contract_Revenue__c ]);
    }
}