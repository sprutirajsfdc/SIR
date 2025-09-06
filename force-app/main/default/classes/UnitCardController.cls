/**
* @File Name : UnitCardController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : May 9, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | May 9, 2025 |   | Initial Version
**/

public class UnitCardController {
    @AuraEnabled(cacheable=true)
    public static Map<String, Integer> getUnitStatusCounts(Id projectId) {
        Map<String, Integer> statusCounts = new Map<String, Integer>();
        Integer total = 0;

        for (AggregateResult ar : [
            SELECT Status__c, COUNT(Id)
            FROM Unit__c
            WHERE Project__c = :projectId
            GROUP BY Status__c
        ]) {
            String status = (String) ar.get('Status__c');
            Integer count = (Integer) ar.get('expr0'); 
            total += count;
            statusCounts.put(status, count);
        }

        // Add total count to the map
        statusCounts.put('Total', total);

        return statusCounts;
    }
}