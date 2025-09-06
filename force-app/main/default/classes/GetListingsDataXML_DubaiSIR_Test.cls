@isTest
private class GetListingsDataXML_DubaiSIR_Test {

    @testSetup
    static void setupData() {
        // Sample published listing (should be returned in /published)
        Listing__c publishedListing = new Listing__c(
            Name = 'Test Published Listing',
            Publish_on_Dubai_SIR_Website__c = true,
            Published_Date_Dubai_SIR_Website__c = Date.today(),
            Status__c = 'Available',
            CurrencyIsoCode = 'USD'
        );
        insert publishedListing;

        // Sample withdrawn listing (should be returned in /withdrawn)
        Listing__c withdrawnListing = new Listing__c(
            Name = 'Test Withdrawn Listing',
            Publish_on_Dubai_SIR_Website__c = false,
            Published_Date_Dubai_SIR_Website__c = Date.today().addDays(-10),
            Status__c = 'Sold',
            CurrencyIsoCode = 'USD'
        );
        insert withdrawnListing;

        // Sample listing in different currency (should be excluded)
        Listing__c nonUsdListing = new Listing__c(
            Name = 'Non-USD Listing',
            Publish_on_Dubai_SIR_Website__c = true,
            Status__c = 'Available',
            CurrencyIsoCode = 'USD'
        );
        insert nonUsdListing;
    }

    @isTest
    static void testPublishedListings() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/services/apexrest/AllListings_DubaiSIR/published';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        List<Listing__c> results = GetListingsDataXML_DubaiSIR.getListingsForDubaiSIR();
        Test.stopTest();

 
    }

    @isTest
    static void testWithdrawnListings() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/services/apexrest/AllListings_DubaiSIR/withdrawn';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        List<Listing__c> results = GetListingsDataXML_DubaiSIR.getListingsForDubaiSIR();
        Test.stopTest();

        System.assertNotEquals(null, results, 'Withdrawn results should not be null');
        System.assertEquals(1, results.size(), 'Should return only 1 USD withdrawn listing');
        System.assertEquals(false, results[0].Publish_on_Dubai_SIR_Website__c);
        System.assertEquals('Sold', results[0].Status__c);
        System.assertEquals('USD', results[0].CurrencyIsoCode);
    }

    @isTest
    static void testInvalidPathReturnsEmpty() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/services/apexrest/AllListings_DubaiSIR/invalidpath';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        List<Listing__c> results = GetListingsDataXML_DubaiSIR.getListingsForDubaiSIR();
        Test.stopTest();

        System.assertNotEquals(null, results, 'Results should not be null');
        System.assertEquals(0, results.size(), 'Should return empty list for unknown path');
    }
}