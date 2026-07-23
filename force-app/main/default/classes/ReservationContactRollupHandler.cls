public class ReservationContactRollupHandler {

    public static void handleAfter(
        List<B25__ReservationContact__c> newList,
        Map<Id, B25__ReservationContact__c> oldMap,
        Boolean isUpdate
    ) {
        Set<Id> reservationIds = new Set<Id>();

        for (B25__ReservationContact__c rc : newList) {
            if (rc.B25__Reservation_Lookup__c != null) {
                reservationIds.add(rc.B25__Reservation_Lookup__c);
            }
        }

        // If update, add old reservation if changed
        if (isUpdate) {
            for (B25__ReservationContact__c rc : newList) {
                B25__ReservationContact__c oldRc = oldMap.get(rc.Id);

                if (oldRc.B25__Reservation_Lookup__c != rc.B25__Reservation_Lookup__c) {
                    if (oldRc.B25__Reservation_Lookup__c != null) {
                        reservationIds.add(oldRc.B25__Reservation_Lookup__c);
                    }
                }
            }
        }

        if (!reservationIds.isEmpty()) {
            rollupCounts(reservationIds);
        }
    }


    public static void handleAfterDelete(List<B25__ReservationContact__c> oldList) {
        Set<Id> reservationIds = new Set<Id>();

        for (B25__ReservationContact__c rc : oldList) {
            if (rc.B25__Reservation_Lookup__c != null) {
                reservationIds.add(rc.B25__Reservation_Lookup__c);
            }
        }

        if (!reservationIds.isEmpty()) {
            rollupCounts(reservationIds);
        }
    }


    private static void rollupCounts(Set<Id> reservationIds) {

        // Maps for values
        Map<Id, Integer> regCount = new Map<Id, Integer>();
        Map<Id, Integer> waitCount = new Map<Id, Integer>();
        Map<Id, Integer> totalCount = new Map<Id, Integer>();


        // -------------------------
        // Total (non-canceled)
        // -------------------------
        for (AggregateResult ar : [
            SELECT B25__Reservation_Lookup__c rid, COUNT(Id) total
            FROM B25__ReservationContact__c
            WHERE B25__Reservation_Lookup__c IN :reservationIds
              AND Status__c != 'Canceled'
            GROUP BY B25__Reservation_Lookup__c
        ]) {
            totalCount.put((Id) ar.get('rid'), (Integer) ar.get('total'));
        }

        // -------------------------
        // Registered
        // -------------------------
        for (AggregateResult ar : [
            SELECT B25__Reservation_Lookup__c rid, COUNT(Id) total
            FROM B25__ReservationContact__c
            WHERE B25__Reservation_Lookup__c IN :reservationIds
              AND Status__c = 'Registered'
            GROUP BY B25__Reservation_Lookup__c
        ]) {
            regCount.put((Id) ar.get('rid'), (Integer) ar.get('total'));
        }

        // -------------------------
        // Waitlist
        // -------------------------
        for (AggregateResult ar : [
            SELECT B25__Reservation_Lookup__c rid, COUNT(Id) total
            FROM B25__ReservationContact__c
            WHERE B25__Reservation_Lookup__c IN :reservationIds
              AND Status__c = 'Waitlist'
            GROUP BY B25__Reservation_Lookup__c
        ]) {
            waitCount.put((Id) ar.get('rid'), (Integer) ar.get('total'));
        }


        // -------------------------
        // Build Update List
        // -------------------------
        List<B25__Reservation__c> updates = new List<B25__Reservation__c>();

        for (Id rid : reservationIds) {
            updates.add(new B25__Reservation__c(
                Id = rid,
                Registered_Reservation_Contacts__c = regCount.containsKey(rid) ? regCount.get(rid) : 0,
                Waitlisted_Reservation_Contacts__c = waitCount.containsKey(rid) ? waitCount.get(rid) : 0,
                Total_Reservation_Contacts__c = totalCount.containsKey(rid) ? totalCount.get(rid) : 0
            ));
        }

        if (!updates.isEmpty()) {
            update updates;
        }
    }
}