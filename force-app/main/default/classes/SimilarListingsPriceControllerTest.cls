/**
* @File Name : SimilarListingsPriceControllerTest.cls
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
private class SimilarListingsPriceControllerTest {

    @isTest
    static void testGetSimilarByPriceWithExistingData() {
        List<Listing__c> listings = [
            SELECT Id, os_ListingPrice_pb__c, Formatted_Listing_Price__c
            FROM Listing__c
            WHERE (os_ListingPrice_pb__c != null OR Formatted_Listing_Price__c != null)
              AND Id IN (
                  SELECT Listing__c
                  FROM Property_Media__c
                  WHERE Public_URL__c != null
              )
            LIMIT 1
        ];

        if (listings.isEmpty()) {
            System.debug('No Listing__c found with a price and media. Skipping test.');
            return;
        }

        Id listingId = listings[0].Id;

        Test.startTest();
        List<SimilarListingsPriceController.ListingTile> similar =
            SimilarListingsPriceController.getSimilarByPrice(listingId);
        Test.stopTest();

        System.assertNotEquals(null, similar, 'Result list should not be null');
        System.debug('Similar listings found: ' + similar.size());

        if (!similar.isEmpty()) {
            SimilarListingsPriceController.ListingTile first = similar[0];
            System.assertNotEquals(null, first.Id, 'Tile ID should not be null');
            System.assertNotEquals(null, first.Name, 'Tile Name should not be null');
            System.assertNotEquals(null, first.ThumbnailUrl, 'Thumbnail URL should not be null');
        }
    }

    @isTest
    static void testGetSimilarByPriceWithNullId() {
        Test.startTest();
        List<SimilarListingsPriceController.ListingTile> result =
            SimilarListingsPriceController.getSimilarByPrice(null);
        Test.stopTest();

        System.assertEquals(0, result.size(), 'Result should be empty when listingId is null');
    }
}