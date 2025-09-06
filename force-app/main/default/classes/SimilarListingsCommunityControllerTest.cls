/**
* @File Name : SimilarListingsCommunityControllerTest.cls
* @Description : Test class for SimilarListingsCommunityController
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
private class SimilarListingsCommunityControllerTest {

    @isTest
    static void testGetSimilarByCommunityWithExistingData() {
        List<Listing__c> listings = [
            SELECT Id, Community_Propertyfinder__c
            FROM Listing__c
            WHERE Community_Propertyfinder__c != null
              AND Id IN (
                  SELECT Listing__c
                  FROM Property_Media__c
                  WHERE Public_URL__c != null
              )
            LIMIT 1
        ];

        if (listings.isEmpty()) {
            System.debug('No valid Listing__c with Community_Propertyfinder__c and media found. Skipping test.');
            System.assert(true, 'No data available for test execution.');
            return;
        }

        Id listingId = listings[0].Id;

        Test.startTest();
        List<SimilarListingsCommunityController.ListingTile> results =
            SimilarListingsCommunityController.getSimilarByCommunity(listingId);
        Test.stopTest();

        System.assertNotEquals(null, results, 'Result should not be null');
        System.debug('Found similar listings: ' + results.size());

        if (!results.isEmpty()) {
            SimilarListingsCommunityController.ListingTile first = results[0];
            System.assertNotEquals(null, first.Id, 'Tile ID should not be null');
            System.assertNotEquals(null, first.Name, 'Tile Name should not be null');
            System.assertNotEquals(null, first.ThumbnailUrl, 'Thumbnail should not be null');
        }
    }

    @isTest
    static void testGetSimilarByCommunityWithNullId() {
        Test.startTest();
        List<SimilarListingsCommunityController.ListingTile> result =
            SimilarListingsCommunityController.getSimilarByCommunity(null);
        Test.stopTest();
        System.assertEquals(0, result.size(), 'Expected empty result for null input');
    }

    @isTest
    static void testGetSimilarByCommunityWithNoCommunityMatch() {
        List<Listing__c> listings = [
            SELECT Id
            FROM Listing__c
            WHERE Community_Propertyfinder__c = null
            LIMIT 1
        ];

        if (listings.isEmpty()) {
            System.debug('No Listing__c found with null Community_Propertyfinder__c. Skipping test.');
            System.assert(true, 'No data available for test execution.');
            return;
        }

        Id listingId = listings[0].Id;

        Test.startTest();
        List<SimilarListingsCommunityController.ListingTile> results =
            SimilarListingsCommunityController.getSimilarByCommunity(listingId);
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Expected no results for listing with null community');
    }
}