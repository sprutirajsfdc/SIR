/**
* @File Name : UnitFieldTracking.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : May 23, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | May 23, 2025 |   | Initial Version
**/

public class UnitFieldTracking {
	 public static void trackChanges(List<Unit__c> newList, List<Unit__c> oldList) {
        List<Field_History_Tracking__c> historyRecords = new List<Field_History_Tracking__c>();

        // Define fields to ignore (system fields)
        Set<String> ignoredFields = new Set<String>{ 'Id', 'LastModifiedDate', 'SystemModstamp' };

        for (Integer i = 0; i < newList.size(); i++) {
            Unit__c oldRec = oldList[i];
            Unit__c newRec = newList[i];

            Map<String, Object> newMap = newRec.getPopulatedFieldsAsMap();

            for (String fieldName : newMap.keySet()) {
                if (ignoredFields.contains(fieldName)) continue;  // skip ignored/system fields

                Object oldValue = oldRec.get(fieldName);
                Object newValue = newRec.get(fieldName);

                if ((oldValue == null && newValue != null) || 
                    (oldValue != null && newValue == null) || 
                    (oldValue != null && newValue != null && !oldValue.equals(newValue))) {
                    
                    Field_History_Tracking__c history = new Field_History_Tracking__c(
                        Unit__c = newRec.Id,
                        Field_Name__c = fieldName,
                        ObjectName__c='Unit__c',
                        Old_Value__c = oldValue != null ? String.valueOf(oldValue) : 'null',
                        New_Value__c = newValue != null ? String.valueOf(newValue) : 'null'
                    );
                    historyRecords.add(history);
                }
            }
        }

        if (!historyRecords.isEmpty()) {
            insert historyRecords;
        }
    }
}