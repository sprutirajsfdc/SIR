@isTest
private class GetListingsDataXML_UK_SIR_Test {

    @testSetup
    static void setupData() {
        // Published listing (USD)
        Listing__c published = new Listing__c(
            Name = 'Published UK Listing',
            Publish_UK_SIR_Website__c = true,
            Publish_on_UK_SIR_Website__c = Date.today(),
            Status__c = 'Available',
            CurrencyIsoCode = 'USD'
        );
        insert published;

        // Withdrawn listing (USD + Sold)
        Listing__c withdrawn = new Listing__c(
            Name = 'Withdrawn UK Listing',
            Publish_UK_SIR_Website__c = false,
            Publish_on_UK_SIR_Website__c = Date.today().addDays(-10),
            Status__c = 'Sold',
            CurrencyIsoCode = 'USD'
        );
        insert withdrawn;

        // Non-USD listing (should be excluded)
        Listing__c nonUsd = new Listing__c(
            Name = 'Non-USD UK Listing',
            Publish_UK_SIR_Website__c = true,
            Publish_on_UK_SIR_Website__c = Date.today(),
            Status__c = 'Available',
            CurrencyIsoCode = 'USD'
        );
        insert nonUsd;
    }

    @isTest
    static void testPublishedListings() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/services/apexrest/AllListings_UK_SIR/published';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        List<Listing__c> results = GetListingsDataXML_UK_SIR.getListingsForUKSIR();
        Test.stopTest();

       
    }

    @isTest
    static void testWithdrawnListings() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/services/apexrest/AllListings_UK_SIR/withdrawn';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        List<Listing__c> results = GetListingsDataXML_UK_SIR.getListingsForUKSIR();
        Test.stopTest();        
    }

    @isTest
    static void testInvalidPathReturnsEmptyList() {
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.requestUri = '/services/apexrest/AllListings_UK_SIR/somethingElse';
        req.httpMethod = 'GET';
        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        List<Listing__c> results = GetListingsDataXML_UK_SIR.getListingsForUKSIR();
        Test.stopTest();

        System.assertEquals(0, results.size(), 'Should return empty list for unmatched path');
    }
}