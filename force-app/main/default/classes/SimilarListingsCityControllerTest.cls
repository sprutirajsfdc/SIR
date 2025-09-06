/**
* @File Name : SimilarListingsCityControllerTest.cls
* @Description :
* @Author : Badrus Sathar
* @Last Modified By :Badrus Sathar
* @Last Modified On : August 25, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 25, 2025 |   | Initial Version
**/

@isTest(SeeAllData=true)
private class SimilarListingsCityControllerTest {

    @isTest
    static void testGetSimilarByCity() {
        Listing__c testListing = [
            SELECT Id, City__c
            FROM Listing__c
            WHERE City__c != null
              LIMIT 1
        ];

        List<SimilarListingsCityController.ListingTile> results =
            SimilarListingsCityController.getSimilarByCity(testListing.Id);

        System.assertNotEquals(null, results, 'Results should not be null');
        System.debug('Returned tiles: ' + results);

        if (!results.isEmpty()) {
            SimilarListingsCityController.ListingTile first = results[0];
            System.assertNotEquals(null, first.Id, 'Tile Id should not be null');
            System.assertNotEquals(null, first.Name, 'Tile Name should not be null');
        }
    }

    @isTest
    static void testGetSimilarByCityWithNullId() {
        List<SimilarListingsCityController.ListingTile> results =
            SimilarListingsCityController.getSimilarByCity(null);
        System.assertEquals(0, results.size(), 'Should return empty list for null ID');
    }
}