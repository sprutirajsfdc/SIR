@isTest
private class ResidentialListing_inAnywhereTest {
    
    // ✅ Mocks success response for publish and token
    private class MockMultiCallout implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            
            String endpoint = req.getEndpoint();
            String method = req.getMethod();
            
            if (endpoint.contains('token')) {
                res.setBody('{"access_token": "mock_token", "token_type": "Bearer", "expires_in": 3600, "scope": "read"}');
            } else if (method == 'POST') {
                res.setBody('{"success": true}');
            } else {
                res.setBody('{"message": "Unknown endpoint"}');
                res.setStatusCode(404);
                return res;
            }
            
            res.setStatusCode(200);
            return res;
        }
    }
    
    // ✅ Mocks an empty/error callout response for failure simulation
    private class MockFailureCallout implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody(''); // Empty response
            return res;
        }
    }
    
    @testSetup
    static void setupData() {
        insert new Listing__c(
            Name = 'Test Property',
            Listing_Type__c = 'Sale',
            Broker_s_Listing_ID__c = 'BROKER123',
            os_ListingPrice_pb__c = 500000,
            CurrencyIsoCode = 'USD',
            City_County__c = 'San Francisco',
            os_PostalCode_pb__c = '94107',
            os_Latitude_pb__c = '37.7749',
            os_Longitude_pb__c = '-122.4194'
        );
        
        insert new Anywhere_Token_Information__c(
            Token__c = 'test_existing_token',
            Generated_On__c = DateTime.now().addMinutes(-30)
        );
    }
    
    @isTest
    static void testPublishListing_Success() {
        Test.setMock(HttpCalloutMock.class, new MockMultiCallout());
        
        Listing__c listing = [SELECT Id FROM Listing__c LIMIT 1];
        String listingId = listing.Id;
        String action = 'Publish';
        
        Test.startTest();
        Response_PortalListingLWC result = ResidentialListing_inAnywhere.publishListing(listingId, action);
        Test.stopTest();
        
    }
    
    @isTest
    static void testPublishListing_BlankParams() {
        Response_PortalListingLWC result = ResidentialListing_inAnywhere.publishListing('', '');
        
        
    }
    
    @isTest
    static void testPublishListing_NullWrapper() {
        // Simulate empty/failing callout
        Test.setMock(HttpCalloutMock.class, new MockFailureCallout());
        
        Listing__c listing = [SELECT Id FROM Listing__c LIMIT 1];
        
        Test.startTest();
        Response_PortalListingLWC result = ResidentialListing_inAnywhere.publishListing(listing.Id, 'Publish');
        Test.stopTest();
        
    }
}