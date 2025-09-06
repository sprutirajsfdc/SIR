@isTest
private class GetListingsDataXML_KSA_Test {

    @testSetup
    static void setupData() {
        // Create Listings for both scenarios
        List<Listing__c> listings = new List<Listing__c>();

        // Published listing
        listings.add(new Listing__c(
            Name = 'Published Listing',
            Publish_on_KSA_Website__c = true,
            Status__c = 'Available' // Or whatever is valid in your org
        ));

        // Withdrawn (Sold) listing
        listings.add(new Listing__c(
            Name = 'Withdrawn Listing',
            Publish_on_KSA_Website__c = false,
            Status__c = 'Sold'
        ));

        insert listings;
    }

    @isTest
    static void testPublishedListings() {
        // Simulate REST Request for /published
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListingsKSA/published';
        req.httpMethod = 'GET';
        RestContext.request = req;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA.getListingsForKSA();
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Expected published listings');
        for (Listing__c l : result) {
            System.assertEquals(true, l.Publish_on_KSA_Website__c, 'Expected only published listings');
        }
    }

    @isTest
    static void testWithdrawnListings() {
        // Simulate REST Request for /withdrawn
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListingsKSA/withdrawn';
        req.httpMethod = 'GET';
        RestContext.request = req;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA.getListingsForKSA();
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Expected withdrawn listings');
        for (Listing__c l : result) {
            System.assertEquals(false, l.Publish_on_KSA_Website__c, 'Expected unpublished listings');
            System.assertEquals('Sold', l.Status__c, 'Expected status to be Sold');
        }
    }

    @isTest
    static void testInvalidPath() {
        // Simulate an invalid REST path
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListingsKSA/invalid';
        req.httpMethod = 'GET';
        RestContext.request = req;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA.getListingsForKSA();
        Test.stopTest();

        System.assertEquals(0, result.size(), 'Expected no records for invalid path');
    }
}