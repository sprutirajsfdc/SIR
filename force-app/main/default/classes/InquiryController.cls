/**
* @File Name : InquiryController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : March 11, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | March 11, 2025 |   | Initial Version
**/

public class InquiryController {
    
    @AuraEnabled(Cacheable=true)
public static List<Inquiry__c> getAccountWithFilters(Integer limitRecords, Map<String, String> filters, Boolean applySpecialFilter) {
    try {
        // ✅ Only this block changed per your request
        Set<String> selectedFields = new Set<String>();
        selectedFields.add('Id');
        selectedFields.add('OwnerId');
        selectedFields.add('Owner.Name');
        selectedFields.add('Community__c');
        selectedFields.add('Community__r.Name');
        selectedFields.add('Status__c');
        selectedFields.add('Sub_Community__c');
        selectedFields.add('Sub_Community__r.Name');
        selectedFields.add('Contact__r.Name');

        // Keep dynamically adding any extra fields from the field set
        for (Schema.FieldSetMember fieldSet : SObjectType.Inquiry__c.FieldSets.Inquiry_Set.getFields()) {
            selectedFields.add(fieldSet.getFieldPath());
        }

        String queryString = 'SELECT ' + String.join(new List<String>(selectedFields), ', ') + ' FROM Inquiry__c';

        List<String> filterConditions = new List<String>();
        for (String fieldName : filters.keySet()) {
            String fieldValue = filters.get(fieldName);
            if (String.isNotBlank(fieldValue)) {
                Schema.DescribeFieldResult fieldResult = Inquiry__c.SObjectType.getDescribe().fields.getMap().get(fieldName).getDescribe();
                Schema.DisplayType fieldType = fieldResult.getType();

                if (fieldType == Schema.DisplayType.Picklist || fieldType == Schema.DisplayType.Reference) {
                    filterConditions.add(fieldName + ' = \'' + String.escapeSingleQuotes(fieldValue) + '\'');
                } else {
                    filterConditions.add(fieldName + ' LIKE \'%' + String.escapeSingleQuotes(fieldValue) + '%\'');
                }
            }
        }

        if (applySpecialFilter) {
            filterConditions.add('(' + getSpecialStatusCondition() + ')');
        }

        if (!filterConditions.isEmpty()) {
            queryString += ' WHERE ' + String.join(filterConditions, ' AND ');
        }

        if (limitRecords != null && limitRecords > 0) {
            queryString += ' LIMIT ' + limitRecords;
        }

        System.debug('⚡ Generated SOQL: ' + queryString);
        return Database.query(queryString);

    } catch (Exception e) {
        System.debug('❌ Error in getAccountWithFilters: ' + e.getMessage());
        throw new AuraHandledException('Error fetching data: ' + e.getMessage());
    }
}


    private static String getSpecialStatusCondition() {
    return '(' +
        '(' +
            'LastNotReachableLogin__c <= LAST_N_DAYS:1 AND Status__c = \'Not Reachable\'' +
        ') OR (' +
            'LastSearchingDateLogin__c <= LAST_N_DAYS:30 AND Status__c = \'Searching\'' +
        ') OR (' +
            'LastViewingDateLogin__c <= LAST_N_DAYS:7 AND Status__c IN (\'Viewing\', \'Offering\')' +
        ') OR (' +
            'Status__c = \'Lost\' AND CreatedDate >= LAST_N_DAYS:2000' +
        ')' +
    ')';
}


    @AuraEnabled(Cacheable = true)
    public static String getFilterFieldLabelAndAPI() {
        List<Map<String, Object>> listOfFieldSet = new List<Map<String, Object>>();
        try {
            for (Schema.FieldSetMember fieldset : SObjectType.Inquiry__c.FieldSets.Inquiry_Filter_set.getFields()) {
                Map<String, Object> fieldMap = new Map<String, Object>();
                String fieldName = fieldset.getFieldPath();

                Schema.DescribeFieldResult fieldResult = Inquiry__c.SObjectType.getDescribe().fields.getMap().get(fieldName).getDescribe();
                String fieldType = fieldResult.getType().name();

                fieldMap.put('label', fieldset.getLabel());
                fieldMap.put('apiName', fieldName);
                fieldMap.put('type', fieldType);

                if (fieldResult.getType() == Schema.DisplayType.Picklist) {
                    List<String> picklistValues = new List<String>();
                    for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
                        picklistValues.add(entry.getValue());
                    }
                    fieldMap.put('picklistValues', picklistValues);
                }

                listOfFieldSet.add(fieldMap);
            }
        } catch (Exception e) {
            System.debug('❌ Error in getFilterFieldLabelAndAPI: ' + e.getMessage());
            throw new AuraHandledException('Error fetching filter field labels: ' + e.getMessage());
        }
        return JSON.serialize(listOfFieldSet);
    }

    @AuraEnabled(Cacheable = true)
    public static String getTableFieldLabelAndAPI() {
        List<Map<String, String>> listOfFieldSet = new List<Map<String, String>>();
        try {
            for (Schema.FieldSetMember fieldset : SObjectType.Inquiry__c.FieldSets.Inquiry_Set.getFields()) {
                Map<String, String> labelAPIMap = new Map<String, String>();
                labelAPIMap.put('label', fieldset.getLabel());
                labelAPIMap.put('apiName', fieldset.getFieldPath());
                listOfFieldSet.add(labelAPIMap);
            }
        } catch (Exception e) {
            System.debug('❌ Error in getTableFieldLabelAndAPI: ' + e.getMessage());
            throw new AuraHandledException('Error fetching table field labels: ' + e.getMessage());
        }
        return JSON.serialize(listOfFieldSet);
    }

    @AuraEnabled(cacheable=true)
public static List<Community__c> getCommunityOptions() {
    return [SELECT Id, Name FROM Community__c where Type__c='Community' ORDER BY Name];
}

 @AuraEnabled(cacheable=true)
public static List<Community__c> getSubCommunityOptions() {
    return [SELECT Id, Name,Type__c FROM Community__c where Type__c='Sub Community' ORDER BY Name];
}
}