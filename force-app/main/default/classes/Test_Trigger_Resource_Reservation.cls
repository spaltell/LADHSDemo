@IsTest
private class Test_Trigger_Resource_Reservation {

    @isTest private static void testDimensionJunctions() {
    
        B25__Reservation_Status__c reservationStatus = new B25__Reservation_Status__c(Name = 'Draft');
        Database.insert(reservationStatus);
        
        FP25__Status__c floorplanStatus = new FP25__Status__c(Name = 'Draft');
        Database.insert(floorplanStatus);
    
        B25__Reservation__c reservation = new B25__Reservation__c();
        reservation.B25__Start__c = DateTime.now();
        reservation.B25__End__c = DateTime.now().addHours(1);
        Database.insert(reservation);
        
        B25__Resource_Type__c resourceType = new B25__Resource_Type__c(Name = 'Resource Type');
        Database.insert(resourceType);


        B25__Resource__c resource = new B25__Resource__c(Name = 'Resource', B25__Resource_Type__c = resourceType.Id); 
        Database.insert(resource);

        Resource_Reservation__c resourceReservation = new Resource_Reservation__c();
        resourceReservation.Reservation__c = reservation.Id;
        resourceReservation.Resource__c = resource.Id; //replace this with the name of the lookup on the dimension junction
        Database.insert(resourceReservation);

        System.assertEquals(1, [SELECT Id FROM B25__Reservation__c].size());
    }  
}