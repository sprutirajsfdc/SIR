@isTest
private class GetListingsDataXML_KSA_LuxuryEstate_Test {

    @testSetup
    static void setupData() {
        List<Listing__c> listings = new List<Listing__c>();

        // Published listing
        listings.add(new Listing__c(
            Name = 'LuxuryEstate Published Listing',
            Publish_on_LuxuryEstate__c = true,
            Status__c = 'Available'
        ));

        // Withdrawn (Sold) listing
        listings.add(new Listing__c(
            Name = 'LuxuryEstate Withdrawn Listing',
            Publish_on_LuxuryEstate__c = false,
            Status__c = 'Sold'
        ));

        // Not matching any condition
        listings.add(new Listing__c(
            Name = 'LuxuryEstate Other Listing',
            Publish_on_LuxuryEstate__c = false,
            Status__c = 'Available'
        ));

        insert listings;
    }

    @isTest
    static void testPublishedListings() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListingsKSA_LuxuryEstate/published';
        req.httpMethod = 'GET';
        RestContext.request = req;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA_LuxuryEstate.getListingsForKSA_LE();
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Expected at least one published listing');
        for (Listing__c l : result) {
            System.assertEquals(true, l.Publish_on_LuxuryEstate__c, 'Expected published listings');
        }
    }

    @isTest
    static void testWithdrawnListings() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListingsKSA_LuxuryEstate/withdrawn';
        req.httpMethod = 'GET';
        RestContext.request = req;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA_LuxuryEstate.getListingsForKSA_LE();
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Expected at least one withdrawn listing');
        for (Listing__c l : result) {
            System.assertEquals(false, l.Publish_on_LuxuryEstate__c, 'Expected withdrawn listings');
            System.assertEquals('Sold', l.Status__c, 'Expected status to be Sold');
        }
    }

    @isTest
    static void testInvalidPathReturnsEmptyList() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListingsKSA_LuxuryEstate/invalid';
        req.httpMethod = 'GET';
        RestContext.request = req;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA_LuxuryEstate.getListingsForKSA_LE();
        Test.stopTest();

        System.assertEquals(0, result.size(), 'Expected no listings for invalid path');
    }
}