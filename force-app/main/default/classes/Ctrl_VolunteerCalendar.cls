public with sharing class Ctrl_VolunteerCalendar {

    @auraenabled
    public static ID getContactID() {
		Contact jonAmos = [SELECT ID FROM Contact WHERE Name = 'Jon Amos'];
        return jonAmos.ID;
    }
}