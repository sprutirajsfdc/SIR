public with sharing class SimilarListingsController {

    public class ListingWrapper {
        @AuraEnabled public Id Id;
        @AuraEnabled public String Name;
        @AuraEnabled public String listingType;  
        @AuraEnabled public String autoId;
        @AuraEnabled public String CommunityName;
        @AuraEnabled public Decimal ListingPrice;
        @AuraEnabled public String ThumbnailUrl;
    }

    @AuraEnabled(cacheable=true)
    public static List<ListingWrapper> getSimilarListings(Id listingId) {
        // Fetch the current listing's name
        Listing__c current = [
            SELECT Id, Name
            FROM Listing__c
            WHERE Id = :listingId
            LIMIT 1
        ];

        if (String.isBlank(current.Name)) {
            return new List<ListingWrapper>();
        }

        // Take the first word only to create search term like '%word%'
        List<String> words = current.Name.split('\\s+');
        String firstWord = words.size() > 0 ? words[0] : current.Name;

        String searchTerm = '%' + firstWord + '%';

        // Query listings with Name LIKE '%firstWord%', excluding current listing
        List<Listing__c> matches = [
            SELECT Id, Name, Community__r.Name, os_ListingPrice_pb__c, Feature_Media__c,
                   Listing_Type__c, Auto_Generated_broker_reference_ID__c
            FROM Listing__c
            WHERE Id != :listingId
            AND Name LIKE :searchTerm
            LIMIT 10
        ];

        List<ListingWrapper> results = new List<ListingWrapper>();

        for (Listing__c l : matches) {
            ListingWrapper lw = new ListingWrapper();
            lw.Id = l.Id;
            lw.Name = l.Name;
            lw.autoId = l.Auto_Generated_broker_reference_ID__c;
            lw.listingType = l.Listing_Type__c;
            lw.CommunityName = (l.Community__r != null) ? l.Community__r.Name : null;
            lw.ListingPrice = l.os_ListingPrice_pb__c;
            lw.ThumbnailUrl = '/resource/default_thumbnail';

            if (String.isNotBlank(l.Feature_Media__c)) {
                try {
                    Map<String, Object> mediaMap = (Map<String, Object>) JSON.deserializeUntyped(l.Feature_Media__c);
                    if (mediaMap != null && mediaMap.containsKey('EPC')) {
                        List<Object> epcList = (List<Object>) mediaMap.get('EPC');
                        if (epcList != null && !epcList.isEmpty()) {
                            Object first = epcList[0];
                            if (first instanceof String) {
                                lw.ThumbnailUrl = (String) first;
                            }
                        }
                    }
                } catch (Exception e) {
                    // fallback to default thumbnail
                }
            }

            results.add(lw);
        }

        return results;
    }
}