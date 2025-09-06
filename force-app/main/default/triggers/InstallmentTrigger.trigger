trigger InstallmentTrigger on Installment__c (before insert) {
 if (Trigger.isBefore && Trigger.isInsert) {
        InstallmentHandler.validateInstallmentLimit(Trigger.new);
    }
}