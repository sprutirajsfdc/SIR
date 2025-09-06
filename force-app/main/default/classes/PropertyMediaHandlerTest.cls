@isTest
private class PropertyMediaHandlerTest {

    @isTest
    static void testUpdateListingWithMediaUrls() {
        // Create a sample listing
        Listing__c listing = new Listing__c(Name = 'Test Listing');
        insert listing;

        // Create sample Property_Media__c records
        Property_Media__c media1 = new Property_Media__c(
            Listing__c = listing.Id,
            Public_URL__c = 'https://example.com/image1.jpg',
            Tag__c = 'Exterior'
        );

        Property_Media__c media2 = new Property_Media__c(
            Listing__c = listing.Id,
            Public_URL__c = 'https://example.com/image2.jpg',
            Tag__c = 'Interior'
        );

        Property_Media__c media3 = new Property_Media__c(
            Listing__c = listing.Id,
            Public_URL__c = 'https://example.com/image3.jpg',
            Tag__c = 'Interior'
        );

        insert new List<Property_Media__c>{ media1, media2, media3 };

        // Simulate the trigger event by passing the changed records
        List<Property_Media__c> changedMediaList = [SELECT Id, Listing__c FROM Property_Media__c WHERE Listing__c = :listing.Id];
        Test.startTest();
        PropertyMediaHandler.updateListingWithMediaUrls(changedMediaList);
        Test.stopTest();

        // Re-query the listing to check the updated JSON field
        listing = [SELECT Feature_Media__c FROM Listing__c WHERE Id = :listing.Id];

        System.assertNotEquals(null, listing.Feature_Media__c, 'Feature_Media__c should not be null');
        System.debug('Updated Feature_Media__c: ' + listing.Feature_Media__c);

        // Deserialize and validate
        Map<String, Object> mediaMap = (Map<String, Object>) JSON.deserializeUntyped(listing.Feature_Media__c);
        System.assert(mediaMap.containsKey('Exterior'), 'Should contain Exterior tag');
        System.assert(mediaMap.containsKey('Interior'), 'Should contain Interior tag');

        List<Object> interiorList = (List<Object>) mediaMap.get('Interior');
        System.assertEquals(2, interiorList.size(), 'There should be 2 media entries for Interior tag');
    }
}