global with sharing class GM_Timeslot_Finder_Action {

    // 1. INPUT REQUEST
    global class Request {
        @InvocableVariable(label='Reservation Record' description='The B25__Reservation__c record.' required=true)
        global B25__Reservation__c reservation;

        @InvocableVariable(label='Start Date' description='Optional. If empty, uses Reservation Start Date.' required=false)
        global Date startOfRange;

        @InvocableVariable(label='End Date' description='Optional. If empty, uses Reservation End Date.' required=false)
        global Date endOfRange;

        @InvocableVariable(label='Duration (Minutes)' description='Optional. If empty, calculates from Reservation Start/End.' required=false)
        global Integer duration;

        @InvocableVariable(label='Interval (Minutes)' required=false)
        global Integer interval;

        @InvocableVariable(label='Use 24-Hour Format?' required=false)
        global Boolean use24HourFormat;

        @InvocableVariable(label='[Complex] Dimension Field Name' description='API Name (e.g. B25__Resource__c)' required=false)
        global String complexDimensionField;

        @InvocableVariable(label='[Complex] Dimension IDs' description='List of IDs to check.' required=false)
        global List<String> complexDimensionIds;

        @InvocableVariable(label='Reservation Contacts' required=false)
        global List<B25__ReservationContact__c> reservationContacts;
    }

    // 2. OUTPUT RESPONSE
    global class Response {
        @InvocableVariable(label='Available Time Slots (Data)')
        global List<TimeSlotResult> timeSlots;

        @InvocableVariable(label='Radio Button Labels' description='Sorted list of strings: "09:00 - 10:00 | Room Name"')
        global List<String> radioButtonLabels;

        @InvocableVariable(label='Text Summary')
        global String textOutput;

        @InvocableVariable(label='Error Message')
        global String errorMessage;
    }

    // 3. TIMESLOT OBJECT (Now Comparable for Sorting)
    global class TimeSlotResult implements Comparable {
        @InvocableVariable global DateTime startTime;
        @InvocableVariable global DateTime endTime;
        @InvocableVariable global String displayString; 
        @InvocableVariable global String resourceId;   
        @InvocableVariable global String resourceName; 

        // Sorting Logic: 1. By Start Time, 2. By Resource Name (A-Z)
        global Integer compareTo(Object compareTo) {
            TimeSlotResult other = (TimeSlotResult) compareTo;
            
            // Sort by Start Time first
            if (this.startTime > other.startTime) return 1;
            if (this.startTime < other.startTime) return -1;

            // If Start Times are equal, sort by Resource Name
            String name1 = (this.resourceName != null) ? this.resourceName : '';
            String name2 = (other.resourceName != null) ? other.resourceName : '';
            return name1.compareTo(name2);
        }
    }

    @InvocableMethod(label='Find GoMeddo Time Slots' description='Finds slots, resolves Resource Names, and Sorts Alphabetically.' category='GoMeddo')
    global static List<Response> findTimeSlots(List<Request> requests) {
        List<Response> responses = new List<Response>();

        for (Request req : requests) {
            Response res = new Response();
            res.timeSlots = new List<TimeSlotResult>();
            res.radioButtonLabels = new List<String>();

            try {
                // --- 1. RESOLVE RESOURCE NAMES ---
                Map<Id, String> resourceNameMap = new Map<Id, String>();
                if (req.complexDimensionIds != null && !req.complexDimensionIds.isEmpty()) {
                    for (B25__Resource__c r : [SELECT Id, Name FROM B25__Resource__c WHERE Id IN :req.complexDimensionIds]) {
                        resourceNameMap.put(r.Id, r.Name);
                    }
                }

                // --- 2. SETUP CONTEXT ---
                B25.TimeSlotFinder.Context context = new B25.TimeSlotFinder.Context();
                context.reservation = req.reservation;
                context.timeSlotContext = new B25.TimeSlotGenerator.Context();

                // Logic to resolve Dates/Duration
                Date searchStart = (req.startOfRange != null) ? req.startOfRange : 
                                   (req.reservation.B25__StartLocal__c != null) ? req.reservation.B25__StartLocal__c.date() : Date.today();
                Date searchEnd = (req.endOfRange != null) ? req.endOfRange : searchStart;
                Integer searchDuration = (req.duration != null) ? req.duration : 60;

                context.timeSlotContext.startOfRange = DateTime.newInstance(searchStart.year(), searchStart.month(), searchStart.day(), 0, 0, 0);
                context.timeSlotContext.endOfRange = DateTime.newInstance(searchEnd.year(), searchEnd.month(), searchEnd.day(), 23, 59, 59);
                context.timeSlotContext.duration = searchDuration;
                context.timeSlotContext.interval = (req.interval != null) ? req.interval : searchDuration;

                // Complex Lookup Setup
                if (String.isNotBlank(req.complexDimensionField) && req.complexDimensionIds != null && !req.complexDimensionIds.isEmpty()) {
                    context.fieldIds = new Map<String, List<Id>>();
                    List<Id> idList = new List<Id>();
                    for (String sId : req.complexDimensionIds) { if(String.isNotBlank(sId)) idList.add((Id)sId); }
                    context.fieldIds.put(req.complexDimensionField, idList);
                }

                if (req.reservationContacts != null && !req.reservationContacts.isEmpty()) {
                    if (context.junctions == null) context.junctions = new Map<String, List<SObject>>();
                    context.junctions.put('B25__Reservation_Contacts__r', req.reservationContacts);
                }

                // --- 3. EXECUTE FINDER ---
                B25.TimeSlotFinder.Result result = B25.TimeSlotFinder.findTimeSlots(context);

                // --- 4. PROCESS RESULTS (Before Sorting) ---
                if (result.timeSlots != null && !result.timeSlots.isEmpty()) {
                    
                    String dateFormat = (req.use24HourFormat == true) ? 'HH:mm' : 'h:mm a';

                    for (B25.TimeSlot ts : result.timeSlots) {
                        
                        // COMPLEX (Pool of Resources)
                        if (ts instanceof B25.TimeSlotWithReservations) {
                            B25.TimeSlotWithReservations complexSlot = (B25.TimeSlotWithReservations) ts;
                            
                            for (B25.Reservation wrapper : complexSlot.reservations) {
                                TimeSlotResult tsr = new TimeSlotResult();
                                tsr.startTime = ts.startDatetime;
                                tsr.endTime = ts.endDatetime;

                                Id rId = wrapper.reservation.B25__Resource__c;
                                tsr.resourceId = rId;
                                tsr.resourceName = resourceNameMap.containsKey(rId) ? resourceNameMap.get(rId) : rId; 
                                
                                // Generate Label (We do this here, but add to list AFTER sort)
                                String timeStr = ts.startDatetime.format(dateFormat) + ' - ' + ts.endDatetime.format(dateFormat);
                                tsr.displayString = timeStr + ' | ' + tsr.resourceName;
                                
                                res.timeSlots.add(tsr);
                            }
                        } 
                        // SIMPLE (Single Resource)
                        else {
                            TimeSlotResult tsr = new TimeSlotResult();
                            tsr.startTime = ts.startDatetime;
                            tsr.endTime = ts.endDatetime;
                            tsr.resourceId = req.reservation.B25__Resource__c;
                            
                            String rName = resourceNameMap.containsKey(tsr.resourceId) ? resourceNameMap.get(tsr.resourceId) : 'Available';
                            String timeStr = ts.startDatetime.format(dateFormat) + ' - ' + ts.endDatetime.format(dateFormat);
                            tsr.displayString = timeStr + ' | ' + rName;
                            tsr.resourceName = rName;

                            res.timeSlots.add(tsr);
                        }
                    }

                    // --- 5. SORT RESULTS & POPULATE LABELS ---
                    res.timeSlots.sort(); // Uses compareTo()

                    // Now populate the String collection in the correct order
                    for(TimeSlotResult sortedTsr : res.timeSlots) {
                        res.radioButtonLabels.add(sortedTsr.displayString);
                    }
                    
                    res.textOutput = 'I found ' + res.timeSlots.size() + ' options.';
                } else {
                    res.textOutput = 'No availability found.';
                }

            } catch (Exception e) {
                res.errorMessage = 'Error: ' + e.getMessage();
                System.debug(LoggingLevel.ERROR, 'GM_Timeslot Error: ' + e.getMessage());
            }

            responses.add(res);
        }
        return responses;
    }
}