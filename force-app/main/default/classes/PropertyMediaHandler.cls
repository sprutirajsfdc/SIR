public class PropertyMediaHandler {

    public static void updateListingWithMediaUrls(List<Property_Media__c> changedMediaList) {
        // Gather all listing IDs impacted
        Set<Id> listingIds = new Set<Id>();
        for (Property_Media__c media : changedMediaList) {
            if (media.Listing__c != null) {
                listingIds.add(media.Listing__c);
            }
        }

        if (listingIds.isEmpty()) return;

        // Query all related media for those listings
        List<Property_Media__c> allMedia = [
            SELECT Listing__c, Public_URL__c, Tag__c
            FROM Property_Media__c
            WHERE Listing__c IN :listingIds
            AND Public_URL__c != null
            AND Tag__c != null
        ];

        // Map<Id, Map<Tag, List<URL>>>
        Map<Id, Map<String, List<String>>> listingMediaMap = new Map<Id, Map<String, List<String>>>();

        for (Property_Media__c media : allMedia) {
            Id listingId = media.Listing__c;
            String tag = media.Tag__c;
            String url = media.Public_URL__c;

            if (!listingMediaMap.containsKey(listingId)) {
                listingMediaMap.put(listingId, new Map<String, List<String>>());
            }

            Map<String, List<String>> tagMap = listingMediaMap.get(listingId);

            if (!tagMap.containsKey(tag)) {
                tagMap.put(tag, new List<String>());
            }

            tagMap.get(tag).add(url);
        }

        // Create list of listings to update
        List<Listing__c> listingsToUpdate = new List<Listing__c>();

        for (Id listingId : listingMediaMap.keySet()) {
            Map<String, List<String>> mediaPerTag = listingMediaMap.get(listingId);

            String jsonBody = JSON.serialize(mediaPerTag);

            listingsToUpdate.add(new Listing__c(
                Id = listingId,
                Feature_Media__c = jsonBody
            ));
        }

        if (!listingsToUpdate.isEmpty()) {
            update listingsToUpdate;
        }
    }
}