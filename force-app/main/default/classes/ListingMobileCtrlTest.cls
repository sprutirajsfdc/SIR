/**
* @File Name : ListingMobileCtrlTest.cls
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
private class ListingMobileCtrlTest {

    @isTest
    static void testGetViewWithExistingData() {
        Listing__c existingListing = [
            SELECT Id
            FROM Listing__c
            WHERE Name != null
            LIMIT 1
        ];

        Test.startTest();
        ListingMobileCtrl.View view = ListingMobileCtrl.getView(existingListing.Id);
        Test.stopTest();

        System.assertNotEquals(null, view, 'Returned view should not be null');
        System.debug('Returned View: ' + view);
    }
}