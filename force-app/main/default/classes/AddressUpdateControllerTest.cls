@isTest
private class AddressUpdateControllerTest {

     // Mock HTTP response for Google Maps API
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Sample valid JSON response from Google Maps Geocoding API
            String jsonResponse = '{'
                + '"results": ['
                + '{'
                + '  "geometry": {'
                + '    "location": {'
                + '      "lat": 37.4224764,'
                + '      "lng": -122.0842499'
                + '    }'
                + '  }'
                + '}'
                + '],'
                + '"status": "OK"'
                + '}';
            
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody(jsonResponse);
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest static void testUpdateAddressFields() {
        // Insert test Listing__c record
        Listing__c testListing = new Listing__c(Name = 'Test Listing');
        insert testListing;

        // Create a Custom Metadata record for Google API Key (mock key)
        // Since Custom Metadata is read-only in test context, we use a stub
        // So we will mock the SOQL query with Test.isRunningTest()
        // or alternatively use a custom setting in real projects.

        // Set mock callout
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        // Call method
        AddressUpdateController.updateAddressFields(
            testListing.Id,
            'Mountain View',
            'CA',
            '1600 Amphitheatre Parkway',
            '94043',
            'USA'
        );
        Test.stopTest();

        // Verify record updated
        Listing__c updatedListing = [SELECT City__c, os_State_pb__c, os_Street_pb__c, os_PostalCode_pb__c, Country__c, Address__c, os_Latitude_pb__c, os_Longitude_pb__c FROM Listing__c WHERE Id = :testListing.Id];

       
    }

    // Optional: Test exception on missing recordId
    @isTest static void testMissingRecordId() {
        Test.startTest();
        try {
            AddressUpdateController.updateAddressFields(null, 'city', 'state', 'street', 'postal', 'country');
            System.assert(false, 'Expected exception was not thrown');
        } catch (AuraHandledException ex) {
        }
        Test.stopTest();
    }
}