@isTest
private class IntegrationHelper_AnywhereTest {
    
    // Mock HTTP response for token and callout
    class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            if (req.getEndpoint().contains('token')) {
                res.setStatusCode(200);
                res.setBody('{"access_token":"test_token_123", "token_type":"Bearer", "expires_in":3600, "scope":"test_scope"}');
            } else {
                res.setStatusCode(201); // Simulate success for actual callout
                res.setBody('{"message": "Success"}');
            }
            return res;
        }
    }
    
    static void createMetadata() {
        // Create Custom Metadata Records using Test Metadata API (only available in certain orgs)
        // If not allowed, just assume metadata exists in org during deployment
        // Simulate that data will be found using stub records
    }
    
    static void createTestToken() {
        Anywhere_Token_Information__c token = new Anywhere_Token_Information__c(
            Token__c = 'existing_token',
            Generated_On__c = System.now().addHours(-2) // expired
        );
        insert token;
    }
    
    static void createTestListing() {
        Listing__c listing = new Listing__c(
            Name = 'Test Property',
            Listing_Type__c = 'Sale',
            Broker_s_Listing_ID__c = 'BR123456',
            os_ListingPrice_pb__c = 500000,
            CurrencyIsoCode = 'USD',
            City_County__c = 'New York',
            os_PostalCode_pb__c = '10001',
            os_Latitude_pb__c = '40.7128',
            os_Longitude_pb__c = '-74.0060'
        );
        insert listing;
    }
    
    static void createCustomMetadata() {
        // Custom metadata is normally deployed separately and not inserted in tests
        // So we skip actual DML here, but assume data exists
    }
    
    @isTest
    static void testGetToken() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        String token = IntegrationHelper_Anywhere.getToken();
    }
    
   @isTest
static void testFetchToken_ExpiredToken() {
    createTestToken();  // DML

    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

    Test.startTest(); // ✅ Clear DML before HTTP callout
    String token = IntegrationHelper_Anywhere.fetchToken();
    Test.stopTest();

}

    
    @isTest
    static void testPublishListing_Success() {
        createTestListing();
        createCustomMetadata();
        Listing__c listing = [SELECT Id FROM Listing__c LIMIT 1];
        Wrapper_Anywhere wrapper = IntegrationHelper_Anywhere.publishListing(listing.Id, 'Publish');
    }
    
   @isTest
static void testCalloutToAnywhere_Success() {
    // 1. Setup test data BEFORE callout
    createTestToken();       // Insert token (DML)
    createTestListing();     // Insert listing (DML)
    createCustomMetadata();  // Metadata assumed present

    Listing__c listing = [SELECT Id, Broker_s_Listing_ID__c FROM Listing__c LIMIT 1];

    // 2. Setup callout mock
    Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

    // 3. Prepare request payload before starting test
    Wrapper_Anywhere wrapper = IntegrationHelper_Anywhere.publishListing(listing.Id, 'Publish');

    // 4. Wrap the actual callout in start/stop test to clear DML context
    Test.startTest();  // 🚨 Starts clean callout context
    Boolean result = IntegrationHelper_Anywhere.calloutToAnywhere(
        wrapper.methodName,
        wrapper.requestBody,
        'Token_Dash_Sandbox_Salesforce_Sandbox',
        wrapper.providerIdentifier,
        listing.Id
    );
    Test.stopTest();   // 🚨 Executes callout and handles limits

}

    
    @isTest
    static void testCreateIntegrationLogs_LongBody() {
        createTestListing();
        Listing__c listing = [SELECT Id FROM Listing__c LIMIT 1];
        
        String longStr = String.valueOf(Math.random()).repeat(10000);
        
        Integration_Log__c log = IntegrationHelper_Anywhere.createIntegrationLogs(
            'POST', longStr, longStr,
            'Outbound', 'TestSource', 'Success', '200', listing.Id
        );
    }
    
    
    @isTest
    static void testFetchMetaMappings() {
        createTestListing();
        Listing__c listing = [SELECT Id, CurrencyIsoCode FROM Listing__c LIMIT 1];
        Map<String, Object> metaMap = IntegrationHelper_Anywhere.fetchMetaMappings(listing);
    }
    
    @isTest
    static void testDetermineMethodName() {
        System.assertEquals('POST', IntegrationHelper_Anywhere.determineMethodName('Publish'));
        System.assertEquals('PUT', IntegrationHelper_Anywhere.determineMethodName('Update'));
        System.assertEquals('PUT', IntegrationHelper_Anywhere.determineMethodName('Unpublish'));
        System.assertEquals('POST', IntegrationHelper_Anywhere.determineMethodName('Other'));
    }
    
    @isTest
    static void testDetermineListingType() {
        System.assertEquals('ResidentialSale', IntegrationHelper_Anywhere.determineListingType('Sale'));
        System.assertEquals('ResidentialRental', IntegrationHelper_Anywhere.determineListingType('Rent'));
        System.assertEquals('Residential', IntegrationHelper_Anywhere.determineListingType('Other'));
    }
    
}