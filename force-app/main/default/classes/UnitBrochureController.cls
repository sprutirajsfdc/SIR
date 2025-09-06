/**
* @File Name : UnitBrochureController .cls
* @Description :
* @Author :
* @Last Modified By : ChangeMeIn@UserSettingsUnder.SFDoc
* @Last Modified On : 04-25-2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | April 22, 2025 |   | Initial Version
**/

public class UnitBrochureController  {
	 @AuraEnabled(cacheable=true)
    public static UnitWrapper getUnitWithImages(Id unitId) {
        Unit__c unit = [SELECT Id, Name, CD_Description_pb__c, CD_Sales_Price__c,Internal_Area__c,Balcony_Area__c,Total_Area__c,CD_Title__c,
                         CD_Bedrooms__c,CD_Bathrooms_US__c FROM Unit__c WHERE Id = :unitId LIMIT 1];

        List<ContentDocumentLink> docLinks = [
            SELECT ContentDocumentId 
            FROM ContentDocumentLink 
            WHERE LinkedEntityId = :unitId
        ];
        
        List<Id> docIds = new List<Id>();
        for (ContentDocumentLink link : docLinks) {
            docIds.add(link.ContentDocumentId);
        }

        List<ContentVersion> versions = [
            SELECT Title, VersionData, ContentDocumentId 
            FROM ContentVersion 
            WHERE ContentDocumentId IN :docIds
        ];

        List<String> imageUrls = new List<String>();
        for (ContentVersion ver : versions) {
            imageUrls.add('/sfc/servlet.shepherd/version/download/' + ver.Id);
        }

        return new UnitWrapper(unit, imageUrls);
    }

    public class UnitWrapper {
        @AuraEnabled public Unit__c unit;
        @AuraEnabled public List<String> imageUrls;

        public UnitWrapper(Unit__c u, List<String> urls) {
            unit = u;
            imageUrls = urls;
        }
    }
}