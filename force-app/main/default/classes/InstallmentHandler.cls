public class InstallmentHandler {
    public static void validateInstallmentLimit(List<Installment__c> newInstallments) {
        System.debug('🚨 Trigger Called: validateInstallmentLimit');

        Set<Id> paymentStructureIds = new Set<Id>();
        for (Installment__c inst : newInstallments) {
            if (inst.Payment_Structure__c != null) {
                paymentStructureIds.add(inst.Payment_Structure__c);
            }
        }

        System.debug('📌 Payment Structure IDs: ' + paymentStructureIds);

        if (paymentStructureIds.isEmpty()) return;

        // Get Payment Structure info
        Map<Id, Payment_Structure__c> paymentStructureMap = new Map<Id, Payment_Structure__c>(
            [SELECT Id, Type_of_Installment__c
             FROM Payment_Structure__c
             WHERE Id IN :paymentStructureIds]
        );

        System.debug('📊 Loaded Payment Structures: ' + paymentStructureMap);

        // Count existing installments
        Map<Id, Integer> installmentCounts = new Map<Id, Integer>();
        for (AggregateResult ar : [
            SELECT Payment_Structure__c paymentStructureId, COUNT(Id) total
            FROM Installment__c
            WHERE Payment_Structure__c IN :paymentStructureIds
            GROUP BY Payment_Structure__c
        ]) {
            Id psId = (Id) ar.get('paymentStructureId');
            Integer count = (Integer) ar.get('total');
            installmentCounts.put(psId, count);
        }

        System.debug('📈 Installment Counts: ' + installmentCounts);

        // Validate new records
        for (Installment__c inst : newInstallments) {
            Id psId = inst.Payment_Structure__c;
            if (psId != null && paymentStructureMap.containsKey(psId)) {
                Payment_Structure__c ps = paymentStructureMap.get(psId);
                Integer existingCount = installmentCounts.containsKey(psId) ? installmentCounts.get(psId) : 0;

                System.debug('🔍 Checking Installment: ' + inst.Id);
                System.debug('🔎 Plan Type: ' + ps.Type_of_Installment__c + ' | Existing Count: ' + existingCount);

                if (ps.Type_of_Installment__c != null &&
                    ps.Type_of_Installment__c.trim().toLowerCase() == 'standard plan' &&
                    existingCount >= 5) {

                    System.debug('❌ Blocking Insert for Installment under Standard Plan');
                    inst.addError('You cannot create more than 5 installments because aleady we have Standard Plan.');
                }
            }
        }
    }
}