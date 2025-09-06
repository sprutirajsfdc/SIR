/**
* @File Name : ListingMediaController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : August 17, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 17, 2025 |   | Initial Version
**/

public with sharing class ListingMediaController {
    @AuraEnabled(cacheable=true)
    public static List<Property_Media__c> getMedia(Id listingId) {
        if (listingId == null) return new List<Property_Media__c>();
        return [
            SELECT Id, Tag__c, Sort_on_Website__c, Public_URL__c
            FROM Property_Media__c
            WHERE Listing__c = :listingId AND Public_URL__c != null
            ORDER BY Sort_on_Website__c ASC NULLS LAST, CreatedDate ASC
        ];
    }

    @AuraEnabled(cacheable=true)
    public static Listing__c getListing(Id listingId) {
        if (listingId == null) return null;
        return [
            SELECT Id, Name, os_PostalCode_pb__c, Description__c, Property_Type__c, Bedrooms__c, Bathrooms__c,Website_Description__c,gsir_property_finder_title__c,
                   os_TotalArea_pb__c, os_ListingPrice_pb__c
            FROM Listing__c 
            WHERE Id = :listingId
            LIMIT 1
        ];
    }
}