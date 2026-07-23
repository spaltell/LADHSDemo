public without sharing class AssignStaff {

List<B25__Reservation__c> reservationsInSystem = [SELECT ID, B25__Resource__r.Name FROM B25__Reservation__c];
List<B25__Staff__c> staff = [SELECT ID FROM B25__Staff__c];

public AssignStaff() {
    
    for(B25__Reservation__c r : reservationsInSystem) {
        assignStaff2(r);
    }
    update reservationsInSystem;
}

public void assignStaff2(B25__Reservation__c res) {
    system.debug(res.B25__Resource__r.Name);
    if(res.B25__Resource__r.Name == 'Event Space 1') {
        res.B25__Staff__c = staff[0].ID;
    } else if(res.B25__Resource__r.Name == 'Event Space 2') {
        res.B25__Staff__c = staff[1].ID;
    } else if(res.B25__Resource__r.Name == 'Meeting Room 1') {
        res.B25__Staff__c = staff[2].ID;
    } else if(res.B25__Resource__r.Name == 'Meeting Room 2') {
        res.B25__Staff__c = staff[3].ID;
    } else if(res.B25__Resource__r.Name == 'Meeting Room A') {
        res.B25__Staff__c = staff[4].ID;
    } else if(res.B25__Resource__r.Name == 'Meeting Room B') {
        res.B25__Staff__c = staff[5].ID;
    } else if(res.B25__Resource__r.Name == 'Meeting Room 3') {
        res.B25__Staff__c = staff[6].ID;
    } else if(res.B25__Resource__r.Name == 'Meeting Room C') {
        res.B25__Staff__c = staff[7].ID;
    } else if(res.B25__Resource__r.Name == 'Meeting Room D') {
        res.B25__Staff__c = staff[8].ID;
    }
  }
}