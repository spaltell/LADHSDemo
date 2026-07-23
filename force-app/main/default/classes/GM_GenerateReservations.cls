public with sharing class GM_GenerateReservations {

    // Configuration Data
    private static final List<String> MEETING_TITLES = new List<String>{'Team Meeting', 'Project Planning', 'Quick Catch-up', 'Briefing', 'HR Meeting', 'Refinement Session', 'Daily Standup', 'Knowledge Session'};
    private static final List<String> EVENT_TITLES = new List<String>{'Gala', 'Wedding Reception', 'Birthday', 'Launch Party', 'Celebration', 'Festival'};

    // Caching
    private static List<B25__Reservation_Status__c> cachedStatuses;
    private static List<Contact> cachedContacts;
    private static List<B25__Staff__c> cachedStaff;
    private static Map<String, Id> resTypeMap;

    /**
     * Entry point: Generates reservations for all Active, Rentable resources.
     */
    public static List<B25__Reservation__c> generate(Date startDay, Integer extraDays) {
        List<B25__Reservation__c> reservations = new List<B25__Reservation__c>();
        
        // 1. Fetch Active & Rentable Resources
        List<B25__Resource__c> resources = [
            SELECT Id, Name, B25__Resource_Type__r.Name
            FROM B25__Resource__c
            WHERE B25__Is_Active__c = true
            AND B25__IsVirtual__c = false
            AND B25__Resource_Type__r.B25__Rentable__c = true
        ];

        for (Integer i = 0; i <= extraDays; i++) {
            Date resDate = startDay.addDays(i);

            for (B25__Resource__c res : resources) {
                String typeName = res.B25__Resource_Type__r.Name;
                
                if (res.Name == 'Event Space 1' || res.Name == 'Event Space 2') {
                    reservations.add(createRes(resDate, 9, 0, 14, 0, getRandom(EVENT_TITLES), res, getRandomStaffId()));
                } else if (res.Name == 'Event Space 1 + 2') {
                    reservations.add(createRes(resDate, 16, 0, 22, 0, getRandom(EVENT_TITLES), res, getRandomStaffId()));
                } else if (typeName == 'Restaurant Table') {
                    addTableSchedules(reservations, resDate, res);
                } else if (typeName == 'Event Space') {
                    addRandomSchedule(reservations, resDate, res, getEventSchedules(), EVENT_TITLES);
                } else if (typeName == 'Meeting Room') {
                    addRandomSchedule(reservations, resDate, res, getMeetingSchedules(), MEETING_TITLES);
                } else {
                    addRandomSchedule(reservations, resDate, res, getMeetingSchedules(), null);
                }
            }
        }

        // 3. Dynamic Type Mapping and Capacity Logic
        Map<String, Id> typeIdMap = getResTypeMap();
        for (B25__Reservation__c r : reservations) {
            finalizeReservation(r, typeIdMap);
        }

        return reservations;
    }

    private static void finalizeReservation(B25__Reservation__c res, Map<String, Id> typeIdMap) {
        String resTypeName = res.B25__Resource__r.B25__Resource_Type__r.Name;
        res.Allow_Conflicts__c = true;

        if (resTypeName == 'Event Space') {
            res.B25__Reservation_Type__c = typeIdMap.get('Event');
            // Logic: Multiple of 10, between 10 and 200
            Integer factor = (Integer)(Math.random() * 20) + 1;
            res.B25__Quantity__c = factor * 10;
            
        } else if (resTypeName == 'Restaurant Table') {
            res.B25__Reservation_Type__c = typeIdMap.get('Dinner Reservation');
        } else {
            // Note: Both 'Meeting Room' and the generic 'Other' resources will default to the 'Meeting' type here
            res.B25__Reservation_Type__c = typeIdMap.get('Meeting');
        }
    }

    private static B25__Reservation__c createRes(Date d, Integer sh, Integer sm, Integer eh, Integer em, String title, B25__Resource__c res, Id staffId) {
        return new B25__Reservation__c(
            B25__StartLocal__c = DateTime.newInstance(d, Time.newInstance(sh, sm, 0, 0)),
            B25__EndLocal__c   = DateTime.newInstance(d, Time.newInstance(eh, em, 0, 0)),
            B25__Title__c      = title,
            B25__Resource__c   = res.Id,
            B25__Resource__r   = res, 
            B25__Status__c     = getRandomStatusId(),
            B25__Contact__c    = getRandomContactId(),
            B25__Staff__c      = staffId
        );
    }

    private static void addTableSchedules(List<B25__Reservation__c> listToFill, Date d, B25__Resource__c res) {
        listToFill.add(createRes(d, 12, 0, 15, 0, 'Lunch', res, null));
        listToFill.add(createRes(d, 16, 0, 18, 0, 'Drinks', res, null));
        listToFill.add(createRes(d, 19, 0, 22, 0, 'Dinner', res, null));
    }

    private static void addRandomSchedule(List<B25__Reservation__c> listToFill, Date d, B25__Resource__c res, List<List<TimeSlot>> schedules, List<String> titlePool) {
        List<TimeSlot> selected = schedules[Integer.valueOf(Math.random() * schedules.size())];
        for (TimeSlot slot : selected) {
            listToFill.add(createRes(d, slot.sh, slot.sm, slot.eh, slot.em, getRandom(titlePool), res, getRandomStaffId()));
        }
    }

    private static Map<String, Id> getResTypeMap() {
        if (resTypeMap == null) {
            resTypeMap = new Map<String, Id>();
            for (B25__Reservation_Type__c rt : [SELECT Id, Name FROM B25__Reservation_Type__c]) {
                resTypeMap.put(rt.Name, rt.Id);
            }
        }
        return resTypeMap;
    }

    private static Id getRandomStatusId() {
        if (cachedStatuses == null) cachedStatuses = [SELECT Id FROM B25__Reservation_Status__c LIMIT 10];
        return cachedStatuses.isEmpty() ? null : cachedStatuses[Math.mod(Math.abs(Crypto.getRandomInteger()), cachedStatuses.size())].Id;
    }

    private static Id getRandomContactId() {
        if (cachedContacts == null) cachedContacts = [SELECT Id FROM Contact LIMIT 50];
        return cachedContacts.isEmpty() ? null : cachedContacts[Math.mod(Math.abs(Crypto.getRandomInteger()), cachedContacts.size())].Id;
    }

    private static Id getRandomStaffId() {
        if (cachedStaff == null) cachedStaff = [SELECT Id FROM B25__Staff__c LIMIT 50];
        return cachedStaff.isEmpty() ? null : cachedStaff[Math.mod(Math.abs(Crypto.getRandomInteger()), cachedStaff.size())].Id;
    }

    private static String getRandom(List<String> source) {
        // Safely returns null if no titles are passed in (for 'Other' resources)
        if (source == null || source.isEmpty()) {
            return null;
        }
        return source[Integer.valueOf(Math.random() * source.size())];
    }

    private class TimeSlot {
        Integer sh, sm, eh, em;
        TimeSlot(Integer sh, Integer sm, Integer eh, Integer em) { this.sh = sh; this.sm = sm; this.eh = eh; this.em = em; }
    }

    private static List<List<TimeSlot>> getMeetingSchedules() {
        return new List<List<TimeSlot>>{
            new List<TimeSlot>{ new TimeSlot(9,0,10,30), new TimeSlot(11,0,12,0), new TimeSlot(13,0,14,30), new TimeSlot(17,30,19,0) },
            new List<TimeSlot>{ new TimeSlot(10,0,12,0), new TimeSlot(14,0,17,0) }
        };
    }

    private static List<List<TimeSlot>> getEventSchedules() {
        return new List<List<TimeSlot>>{
            new List<TimeSlot>{ new TimeSlot(9,0,15,0), new TimeSlot(16,0,22,0) },
            new List<TimeSlot>{ new TimeSlot(18,0,23,0) }
        };
    }
}