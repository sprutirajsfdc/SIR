@isTest
private class GetListingsDataXML_KSA_Properstar_Test {

    @testSetup
    static void setupTestData() {
        List<Listing__c> listings = new List<Listing__c>();

        // Published listing
        listings.add(new Listing__c(
            Name = 'Properstar Published',
            Published_On_Properstar__c = true,
            Status__c = 'Available'
        ));

        // Withdrawn listing
        listings.add(new Listing__c(
            Name = 'Properstar Withdrawn',
            Published_On_Properstar__c = false,
            Status__c = 'Sold'
        ));

        // Listing that does not match any case
        listings.add(new Listing__c(
            Name = 'Properstar Other',
            Published_On_Properstar__c = false,
            Status__c = 'Available'
        ));

        insert listings;
    }

    @isTest
    static void testPublishedListings() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListingsKSA_Properstar/published';
        req.httpMethod = 'GET';
        RestContext.request = req;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA_Properstar.getListingsForProperstar();
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Expected at least one published listing');

        for (Listing__c listing : result) {
            System.assertEquals(true, listing.Published_On_Properstar__c, 'Expected published listing');
        }
    }

    @isTest
    static void testWithdrawnListings() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListingsKSA_Properstar/withdrawn';
        req.httpMethod = 'GET';
        RestContext.request = req;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA_Properstar.getListingsForProperstar();
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Expected at least one withdrawn listing');

        for (Listing__c listing : result) {
            System.assertEquals(false, listing.Published_On_Properstar__c, 'Expected withdrawn listing');
            System.assertEquals('Sold', listing.Status__c, 'Expected status = Sold');
        }
    }

    @isTest
    static void testInvalidPathReturnsEmptyList() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListingsKSA_Properstar/invalid';
        req.httpMethod = 'GET';
        RestContext.request = req;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA_Properstar.getListingsForProperstar();
        Test.stopTest();

        System.assertEquals(0, result.size(), 'Expected empty list for invalid path');
    }
}