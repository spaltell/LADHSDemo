global class CustomFormLogic implements B25.Form.Customizer {
    
    global void customize(B25.Form form) {
        form.getLookup(B25__Reservation__c.B25__Staff__c).onSearch(new StaffSearchHandler());
        //form.getRelatedList(B25__ReservationContact__c.SObjectType).onSearch(new ContactSearchHandler());
    }
    
    global class StaffSearchHandler extends B25.SearchHandler {
        global override B25.SearchResultCollection getSearchResults(B25.SearchContext searchContext) {
            searchContext.setMetaTemplate('{0}', new List<String>{'Employment__c'});
            String employment = searchContext.getForm().getReservation().Employment_Type__c;
            if(!String.isBlank(employment)) {
                List<String> employmentTypes = employment.split(';');
                List<String> quotedEmploymentTypes = new List<String>();
                for (String employmentType : employmentTypes) {
                    quotedEmploymentTypes.add('\'' + employmentType + '\'');
                }
                searchContext.addCondition('Employment__c IN (' + String.join(quotedEmploymentTypes,',') +')');
            }
            return searchContext.getDefaultResults();
        }
    }
}