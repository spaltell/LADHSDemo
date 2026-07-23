public with sharing class CreateReservationsController {

    @AuraEnabled
    public static void startCreateReservationsBatch(Date startDateIn, Integer extraDaysIn) {
        if(startDateIn == null) {
            if(extraDaysIn == null) {
                CreateReservationsBatch batchInstance = new CreateReservationsBatch(System.today(), 0);
                Database.executeBatch(batchInstance, 20);
            } else {
                CreateReservationsBatch batchInstance = new CreateReservationsBatch(System.today(), extraDaysIn);
                Database.executeBatch(batchInstance, 20);
            }
        } else if (extraDaysIn == null) {
            CreateReservationsBatch batchInstance = new CreateReservationsBatch(startDateIn, 0);
            Database.executeBatch(batchInstance, 20);
        } else {
            CreateReservationsBatch batchInstance = new CreateReservationsBatch(startDateIn, extraDaysIn);
            Database.executeBatch(batchInstance, 20);
        }
    }

    @AuraEnabled
    public static void deleteReservations() {
        DeleteReservations batchDeleteInstance = new DeleteReservations();
        Database.executeBatch(batchDeleteInstance, 500);
    }
}