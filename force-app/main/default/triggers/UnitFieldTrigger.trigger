trigger UnitFieldTrigger on Unit__c (after update) {
    if (Trigger.isAfter && Trigger.isUpdate) {
        UnitFieldTracking.trackChanges(Trigger.New, Trigger.Old);
    }
}