public class Ctrl_ReservationExtension {

    private final B25__Reservation__c res;
    public List<B25__Reservation__c> reservations;

    
    public Ctrl_ReservationExtension(ApexPages.StandardController stdController) {
        this.res = (B25__Reservation__c)stdController.getRecord();
    }
    

    public List<B25__Reservation__c> getReservations() {
       return [SELECT Id, B25__Title__c, B25__Resource__r.Name, B25__Reservation__c.B25__StartLocal__c,
                                    B25__EndLocal__c, B25__Quantity__c,B25__Account__r.Name,
                                    B25__Notes__c,
                                        (SELECT Id, B25__Quantity__c, B25__Service__r.Name,
                                           B25__Time__c, B25__Notes__c
                                           FROM B25__ServiceReservations__r
                                        )
                                    FROM B25__Reservation__c
                                    WHERE Id = :res.Id];
    }
}