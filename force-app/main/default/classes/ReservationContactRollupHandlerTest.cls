@IsTest
private class ReservationContactRollupHandlerTest {

    /**
     * Helper to create a Reservation.
     */
    private static B25__Reservation__c createReservation(String nameSuffix) {
        B25__Reservation__c res = new B25__Reservation__c(B25__StartLocal__c = Datetime.now(), B25__EndLocal__c = DateTime.now().addHours(1));
        insert res;
        return res;
    }

    /**
     * Helper to create a ReservationContact.
     * Add any additional required fields here if needed.
     */
    private static B25__ReservationContact__c createReservationContact(
        Id reservationId,
        String status
    ) {
        B25__ReservationContact__c rc = new B25__ReservationContact__c(
            B25__Reservation_Lookup__c = reservationId,
            Status__c = status
        );
        // Add other required fields if needed
        return rc;
    }

    @IsTest
    static void testInsertRollup() {
        B25__Reservation__c res = createReservation('Insert');

        // 2 Registered, 1 Waitlist, 1 Canceled
        List<B25__ReservationContact__c> contacts = new List<B25__ReservationContact__c>{
            createReservationContact(res.Id, 'Registered'),
            createReservationContact(res.Id, 'Registered'),
            createReservationContact(res.Id, 'Waitlist'),
            createReservationContact(res.Id, 'Canceled')
        };

        Test.startTest();
        insert contacts; // fires after insert trigger
        Test.stopTest();

        // Reload reservation and assert rollups
        res = [
            SELECT Registered_Reservation_Contacts__c,
                   Waitlisted_Reservation_Contacts__c,
                   Total_Reservation_Contacts__c
            FROM B25__Reservation__c
            WHERE Id = :res.Id
        ];

        System.assertEquals(2, res.Registered_Reservation_Contacts__c,
            'Registered count should be 2');
        System.assertEquals(1, res.Waitlisted_Reservation_Contacts__c,
            'Waitlisted count should be 1');
        System.assertEquals(3, res.Total_Reservation_Contacts__c,
            'Total (non-canceled) count should be 3');
    }

    @IsTest
    static void testUpdateStatusRollup() {
        B25__Reservation__c res = createReservation('UpdateStatus');

        // 2 Registered
        List<B25__ReservationContact__c> contacts = new List<B25__ReservationContact__c>{
            createReservationContact(res.Id, 'Registered'),
            createReservationContact(res.Id, 'Registered')
        };

        insert contacts;

        // Change one from Registered to Canceled
        B25__ReservationContact__c toUpdate = [
            SELECT Id, Status__c, B25__Reservation_Lookup__c
            FROM B25__ReservationContact__c
            WHERE B25__Reservation_Lookup__c = :res.Id
            LIMIT 1
        ];
        toUpdate.Status__c = 'Canceled';

        Test.startTest();
        update toUpdate; // fires after update trigger
        Test.stopTest();

        // Reload reservation and assert rollups
        res = [
            SELECT Registered_Reservation_Contacts__c,
                   Waitlisted_Reservation_Contacts__c,
                   Total_Reservation_Contacts__c
            FROM B25__Reservation__c
            WHERE Id = :res.Id
        ];

        System.assertEquals(1, res.Registered_Reservation_Contacts__c,
            'Registered count should be 1 after status change');
        System.assertEquals(0, res.Waitlisted_Reservation_Contacts__c,
            'Waitlisted count should be 0');
        System.assertEquals(1, res.Total_Reservation_Contacts__c,
            'Total (non-canceled) count should be 1');
    }

    @IsTest
    static void testMoveContactBetweenReservations() {
        B25__Reservation__c res1 = createReservation('MoveFrom');
        B25__Reservation__c res2 = createReservation('MoveTo');

        B25__ReservationContact__c rc = createReservationContact(res1.Id, 'Registered');
        insert rc;

        // Move the contact from res1 to res2
        rc = [
            SELECT Id, B25__Reservation_Lookup__c, Status__c
            FROM B25__ReservationContact__c
            WHERE B25__Reservation_Lookup__c = :res1.Id
            LIMIT 1
        ];
        rc.B25__Reservation_Lookup__c = res2.Id;

        Test.startTest();
        update rc; // fires after update trigger, should rollup for both res1 and res2
        Test.stopTest();

        // Reload reservations
        res1 = [
            SELECT Registered_Reservation_Contacts__c,
                   Waitlisted_Reservation_Contacts__c,
                   Total_Reservation_Contacts__c
            FROM B25__Reservation__c
            WHERE Id = :res1.Id
        ];
        res2 = [
            SELECT Registered_Reservation_Contacts__c,
                   Waitlisted_Reservation_Contacts__c,
                   Total_Reservation_Contacts__c
            FROM B25__Reservation__c
            WHERE Id = :res2.Id
        ];

        // res1 should now have zero
        System.assertEquals(0, res1.Registered_Reservation_Contacts__c,
            'res1 Registered count should be 0 after move');
        System.assertEquals(0, res1.Waitlisted_Reservation_Contacts__c,
            'res1 Waitlisted count should be 0 after move');
        System.assertEquals(0, res1.Total_Reservation_Contacts__c,
            'res1 Total count should be 0 after move');

        // res2 should now have one registered
        System.assertEquals(1, res2.Registered_Reservation_Contacts__c,
            'res2 Registered count should be 1 after move');
        System.assertEquals(0, res2.Waitlisted_Reservation_Contacts__c,
            'res2 Waitlisted count should be 0 after move');
        System.assertEquals(1, res2.Total_Reservation_Contacts__c,
            'res2 Total count should be 1 after move');
    }

    @IsTest
    static void testDeleteRollup() {
        B25__Reservation__c res = createReservation('Delete');

        List<B25__ReservationContact__c> contacts = new List<B25__ReservationContact__c>{
            createReservationContact(res.Id, 'Registered'),
            createReservationContact(res.Id, 'Registered'),
            createReservationContact(res.Id, 'Waitlist')
        };

        insert contacts;

        // Delete one registered contact
        B25__ReservationContact__c toDelete = [
            SELECT Id, B25__Reservation_Lookup__c, Status__c
            FROM B25__ReservationContact__c
            WHERE B25__Reservation_Lookup__c = :res.Id
              AND Status__c = 'Registered'
            LIMIT 1
        ];

        Test.startTest();
        delete toDelete; // fires after delete trigger
        Test.stopTest();

        // Reload reservation and assert rollups
        res = [
            SELECT Registered_Reservation_Contacts__c,
                   Waitlisted_Reservation_Contacts__c,
                   Total_Reservation_Contacts__c
            FROM B25__Reservation__c
            WHERE Id = :res.Id
        ];

        System.assertEquals(1, res.Registered_Reservation_Contacts__c,
            'Registered count should be 1 after deletion');
        System.assertEquals(1, res.Waitlisted_Reservation_Contacts__c,
            'Waitlisted count should be 1 after deletion');
        System.assertEquals(2, res.Total_Reservation_Contacts__c,
            'Total (non-canceled) count should be 2 after deletion');
    }
}