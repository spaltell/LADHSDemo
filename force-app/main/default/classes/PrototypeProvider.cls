global with sharing class PrototypeProvider implements System.Callable {
        public Object call(String action, Map<String, Object> args) {
            if(action == 'getPrototypeForTemplate'){
                B25__Reservation__c reservation = (B25__Reservation__c) args.get('reservation');
                B25__Reservation_Template__c template = (B25__Reservation_Template__c) args.get('template');
                Id templateId = template.Id;
                Id definiteStatusId = [SELECT ID FROM B25__Reservation_Status__c WHERE Name = 'Definite'].Id;
                Id classroomSessionId = [SELECT ID FROM B25__Reservation_Type__c WHERE Name = 'Classroom Session'].Id;
                template = [SELECT ID, Course__c, Course__r.Teacher__c, Course__r.Classroom__c FROM B25__Reservation_Template__c WHERE Id = :templateId];
                reservation.Course__c = template.Course__c;
                reservation.B25__Staff__c = template.Course__r.Teacher__c;
                reservation.B25__Resource__c = template.Course__r.Classroom__c;
                reservation.B25__Reservation_Type__c = classroomSessionId;
                reservation.B25__Status__c = definiteStatusId;
                return reservation;
            }
            return null;
        }
    }