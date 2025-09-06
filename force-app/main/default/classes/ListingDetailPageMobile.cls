/**
* @File Name : ListingDetailPageMobile.cls
* @Description :
* @Author : Badrus Sathar
* @Last Modified By :Badrus Sathar
* @Last Modified On : August 24, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 24, 2025 |   | Initial Version
**/

public with sharing class ListingDetailPageMobile {
    
    public class FieldInfo {
        @AuraEnabled public String apiName;   
        @AuraEnabled public String label;     
        @AuraEnabled public String dataType;  
    }

    @AuraEnabled(cacheable=true)
    public static List<FieldInfo> getFieldSetFields(String objectApiName, String fieldSetApiName, Integer maxFields) {
        if (String.isBlank(objectApiName) || String.isBlank(fieldSetApiName)) {
            throw new AuraHandledException('objectApiName and fieldSetApiName are required.');
        }
        Integer limitN = (maxFields == null || maxFields <= 0) ? 20 : Math.min(maxFields, 100);

        Schema.SObjectType sType = Schema.getGlobalDescribe().get(objectApiName);
        if (sType == null) {
            throw new AuraHandledException('Unknown object: ' + objectApiName);
        }

        Schema.DescribeSObjectResult sDescribe = sType.getDescribe();
        Map<String, Schema.SObjectField> fieldsMap = sDescribe.fields.getMap();

        Schema.FieldSet fset = sDescribe.fieldSets.getMap().get(fieldSetApiName);
        if (fset == null) {
            throw new AuraHandledException('Field Set not found: ' + fieldSetApiName + ' on ' + objectApiName);
        }

        List<FieldInfo> out = new List<FieldInfo>();
        for (Schema.FieldSetMember m : fset.getFields()) {
            Schema.SObjectField sof = fieldsMap.get(m.getFieldPath());
            if (sof == null) continue;

            Schema.DescribeFieldResult fd = sof.getDescribe();
            if (!fd.isAccessible()) continue;

            FieldInfo fi = new FieldInfo();
            fi.apiName  = m.getFieldPath();                           
            fi.label    = String.isBlank(m.getLabel()) ? fd.getLabel() : m.getLabel();
            fi.dataType = String.valueOf(fd.getType());               
            out.add(fi);

            if (out.size() >= limitN) break;
        }
        return out;
    }

    @AuraEnabled(cacheable=true)
    public static List<FieldInfo> getMobileFieldSetFields(String objectApiName, Integer maxFields) {
        return getFieldSetFields(objectApiName, 'DetailPageMobile', maxFields);
    }
}