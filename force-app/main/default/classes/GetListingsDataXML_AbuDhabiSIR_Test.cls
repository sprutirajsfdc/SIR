@isTest
public class GetListingsDataXML_AbuDhabiSIR_Test {
@TestSetup
    static void setupTestData() {
        List<Listing__c> testListings = new List<Listing__c>();

        // Published listing (USD)
        testListings.add(new Listing__c(
            Name = 'Test Listing Published',
            Publish_on_Abu_Dhabi_SIR_Website__c = true,
            Published_Date_Abu_Dhabi_SIR_Website__c = Date.today(),
            Status__c = 'Active',
            CurrencyIsoCode = 'USD'
        ));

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
    

    @IsTest
    static void testPublishedListings() {
        // Simulate REST request for /published
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListings_AbuDhabiSIR/published';
        req.httpMethod = 'GET';
        RestContext.request = req;

        List<Listing__c> result = GetListingsDataXML_AbuDhabiSIR.getListingsForAbuDhabiSIR();

    }

    @IsTest
    static void testWithdrawnListings() {
        // Simulate REST request for /withdrawn
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListings_AbuDhabiSIR/withdrawn';
        req.httpMethod = 'GET';
        RestContext.request = req;

        List<Listing__c> result = GetListingsDataXML_AbuDhabiSIR.getListingsForAbuDhabiSIR();

    }

    @IsTest
    static void testInvalidPath() {
        // Simulate REST request for unknown path
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListings_AbuDhabiSIR/invalidpath';
        req.httpMethod = 'GET';
        RestContext.request = req;
        List<Listing__c> result = GetListingsDataXML_AbuDhabiSIR.getListingsForAbuDhabiSIR();

    }
}