global with sharing class CustomContextMenu implements System.Callable {

    global Object call(String action, Map<String, Object> parameters) {
    
        if (action != 'contextMenu') {
            return null;
        }
        
        List<Map<String, Object>> defaultMenu = (List<Map<String, Object>>) parameters.get('defaultContextMenu');
        /*
        // Update the single resource calendar link
        for (Map<String, Object> menuItem : defaultMenu) {
            if (menuItem.get('uniqueId') == 'SingleCalendarLink') {
                String calendarName = 'customSingleCalendar'; // this must be the uniqueName of an existing calendar record
                String urlTemplate = Page.B25__SingleResourceCalendarWrapper.getUrl() + '?recordId={dimensionRecordId}&calendar=' + calendarName;
                menuItem.put('urlTemplate', urlTemplate);
            }
        }
        */
        // remove the 'View in Salesforce' and 'View in Booker25' links
        Integer i = 0;
        while (i < defaultMenu.size()) {
            String uniqueId = (String) defaultMenu[i].get('uniqueId');
            if (uniqueId == 'SingleCalendarLink' || uniqueId == 'ViewInBooker25') {
                defaultMenu.remove(i);
            } else {
                i += 1;
            }
        }
        
        return defaultMenu;
    }
}