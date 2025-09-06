trigger InquiryFiledTrigger on Inquiry__c (after insert, after update) {
    if (Trigger.isAfter && Trigger.isUpdate) {
        InquiryFieldTracking.trackChanges(Trigger.new, Trigger.old);
    }
}