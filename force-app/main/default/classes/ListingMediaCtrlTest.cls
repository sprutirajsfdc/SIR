/**
* @File Name : ListingMediaCtrlTest.cls
* @Description :
* @Author : Badrus Sathar
* @Last Modified By : Badrus Sathar
* @Last Modified On : August 25, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 25, 2025 |   | Initial Version
**/

@isTest(SeeAllData=true)
private class ListingMediaCtrlTest {

    @isTest
    static void testGetMediaWithExistingData() {
        List<Listing__c> listingsWithMedia = [
            SELECT Id FROM Listing__c
            WHERE Id IN (
                SELECT Listing__c FROM Property_Media__c WHERE Public_URL__c != null
            )
            LIMIT 1
        ];

        if (listingsWithMedia.isEmpty()) {
            System.debug('No Listing__c records with related Property_Media__c found. Skipping test.');
            return;
        }

        Id recordId = listingsWithMedia[0].Id;

        Test.startTest();
        List<ListingMediaCtrl.MediaInfo> mediaList = ListingMediaCtrl.getMedia(recordId);
        Test.stopTest();

        System.assertNotEquals(null, mediaList, 'Media list should not be null');
        System.assert(mediaList.size() > 0, 'Media list should contain at least one item');

        for (ListingMediaCtrl.MediaInfo media : mediaList) {
            System.assertNotEquals(null, media.url, 'Media URL should not be null');
            System.assertEquals(media.url, media.thumbUrl, 'Thumb URL should match main URL');
        }
    }

    @isTest
    static void testGetMediaWithNullId() {
        Test.startTest();
        List<ListingMediaCtrl.MediaInfo> result = ListingMediaCtrl.getMedia(null);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(0, result.size(), 'Result should be empty for null ID');
    }
}