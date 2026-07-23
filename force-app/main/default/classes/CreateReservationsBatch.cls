public with sharing class CreateReservationsBatch implements Database.Batchable<sObject>, Database.Stateful  {

    private Date startDay;
    private Integer extraDays;

    public CreateReservationsBatch(Date startDayIn, Integer extraDaysIn) {
        this.startDay = startDayIn;
        this.extraDays = extraDaysIn;
    }

    public List<B25__Reservation__c> start(Database.BatchableContext bc) {
        List<B25__Reservation__c> listOfReservations = Util_Helper.generateReservations(startDay, extraDays);
        return listOfReservations;
    }

    public void execute(Database.BatchableContext bc, List<B25__Reservation__c> records){
        Database.insert(records);
    }
    
    public void finish(Database.BatchableContext bc){
        // execute any post-processing operations
    }
}