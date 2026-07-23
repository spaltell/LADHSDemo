trigger ReservationContactTrigger on B25__ReservationContact__c (
    after insert, after update, after delete
) {
    if (Trigger.isInsert || Trigger.isUpdate) {
        ReservationContactRollupHandler.handleAfter(
            Trigger.new,
            Trigger.oldMap,
            Trigger.isUpdate
        );
    }

    if (Trigger.isDelete) {
        ReservationContactRollupHandler.handleAfterDelete(Trigger.old);
    }
}