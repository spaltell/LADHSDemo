public with sharing class DeleteReservations implements Database.Batchable<sObject>, Database.Stateful {
    public List<B25__Reservation__c> start(Database.BatchableContext bc) {
        List<B25__Reservation__c> listOfReservations = [SELECT ID FROM B25__Reservation__c];
        return listOfReservations;
    }

    public void execute(Database.BatchableContext bc, List<B25__Reservation__c> records){
        Database.delete(records);
    }

    public void finish(Database.BatchableContext bc){
        // execute any post-processing operations
    }
}