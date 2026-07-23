public without sharing class AssignAccount {

List<B25__Reservation__c> reservationsInSystem = [SELECT ID, B25__Resource__r.Name FROM B25__Reservation__c];
List<Account> accounts = [SELECT ID FROM Account];

    public AssignAccount() {
    
        for(B25__Reservation__c r : reservationsInSystem) {
            Integer i = Math.floor( Math.Random() * accounts.size() ).IntValue();
            r.B25__Account__c = accounts[i].ID;
        }
        update reservationsInSystem;
    }
}