public  with sharing class PropertyListingmedia {
 @AuraEnabled(cacheable=true)
    public static Map<String, Object> getListingDetailsWithMedia(Id listingId) {
        Listing__c listing = [
            SELECT Id, Name, os_ListingPrice_pb__c, Listing_Address__c,Address__c,Auto_Generated_broker_reference_ID__c,Property_Type__c,Mandate__c,Listing_Type__c,Owner.Name,os_TotalArea_pb__c,Bedrooms__c,Bathrooms__c,Status__c
            FROM Listing__c
            WHERE Id = :listingId
            LIMIT 1
        ];

        List<Property_Media__c> mediaList = [
            SELECT Id, Name, Public_URL__c
            FROM Property_Media__c
            WHERE Listing__c = :listingId
        ];

        return new Map<String, Object>{
            'listing' => listing,
            'media' => mediaList
        };
    }

    // Get metadata for datatable columns from FieldSet: Listing_Set
    @AuraEnabled(cacheable = true)
    public static String getTableFieldLabelAndAPI() {
        List<Map<String, String>> listOfFieldSet = new List<Map<String, String>>();
        try {
            for (Schema.FieldSetMember fieldset : SObjectType.Listing__c.FieldSets.Listing_Set.getFields()) {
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
}