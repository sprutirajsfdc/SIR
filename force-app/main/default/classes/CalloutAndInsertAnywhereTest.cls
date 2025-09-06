@isTest
private class CalloutAndInsertAnywhereTest {

    // Mock successful HTTP response
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"access_token": "mock_access_token"}');
            return res;
        }
    }

    // Mock error HTTP response
    private class MockErrorHttpCalloutMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"error":"Internal Server Error"}');
            return res;
        }
    }

    @testSetup
    static void setupTestData() {
        insert new Anywhere_Token_Information__c(
            Token__c = 'old_token',
            Generated_On__c = DateTime.now().addHours(-2)
        );

        insert new Listing__c(
            Name = 'Test Listing',
            Listing_Type__c = 'Sale',
            Broker_s_Listing_ID__c = 'BR1234',
            os_ListingPrice_pb__c = 500000,
            os_Latitude_pb__c = '40.7128',
            os_Longitude_pb__c = '-74.0060',
            City_County__c = 'New York',
            os_PostalCode_pb__c = '10001',
            Description__c = 'Test Description'
        );
    }

    static testMethod void testExecuteAnywhereCallout_Success() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Id listingId = [SELECT Id FROM Listing__c LIMIT 1].Id;

        Test.startTest();
        CalloutAndInsertAnywhere.executeAnywhereCallout(new List<String>{ listingId });
        Test.stopTest();

        System.assert([SELECT COUNT() FROM Integration_Log__c] > 0, 'Integration logs should be created.');
    }

    static testMethod void testExecuteAnywhereCallout_NoListingIds() {
        Test.startTest();
        CalloutAndInsertAnywhere.executeAnywhereCallout(new List<String>()); // empty list
        Test.stopTest();
    }

    static testMethod void testGetToken_Success() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        String token = CalloutAndInsertAnywhere.getToken();
        Test.stopTest();

        System.assertNotEquals(null, token, 'Token should be returned.');
    }

    static testMethod void testCalloutToAnywhere_Success() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        CalloutAndInsertAnywhere.calloutToAnywhere('POST', '{"key":"value"}', 'Token_Dash_Sandbox_Salesforce_Sandbox', null, null);
        Test.stopTest();

        System.assert([SELECT COUNT() FROM Integration_Log__c] > 0, 'Integration log for callout should exist.');
    }

    static testMethod void testCalloutToAnywhere_Error() {
        Test.setMock(HttpCalloutMock.class, new MockErrorHttpCalloutMock());

        Test.startTest();
        CalloutAndInsertAnywhere.calloutToAnywhere('POST', '{"key":"value"}', 'Invalid_DevName', null, null);
        Test.stopTest();

        System.assert([SELECT COUNT() FROM Integration_Log__c] > 0, 'Error log should be created.');
    }

    static testMethod void testValidateAndRefreshToken_RefreshRequired() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Anywhere_Token_Information__c tokenInfo = [SELECT Id, Token__c, Generated_On__c FROM Anywhere_Token_Information__c LIMIT 1];
        tokenInfo.Generated_On__c = DateTime.now().addHours(-3);

        Test.startTest();
        String token = CalloutAndInsertAnywhere.validateAndRefreshToken(tokenInfo);
        Test.stopTest();

        System.assertNotEquals(null, token, 'Token should be refreshed.');
    }

    static testMethod void testValidateAndRefreshToken_NoRefreshRequired() {
        Anywhere_Token_Information__c tokenInfo = [SELECT Id, Token__c, Generated_On__c FROM Anywhere_Token_Information__c LIMIT 1];
        tokenInfo.Generated_On__c = DateTime.now(); // freshly generated

        Test.startTest();
        String token = CalloutAndInsertAnywhere.validateAndRefreshToken(tokenInfo);
        Test.stopTest();

        System.assertNotEquals(null, token, 'Token should remain same.');
    }
    static testMethod void testExecuteAnywhereCallout_Exception() {
    Test.startTest();
    CalloutAndInsertAnywhere.executeAnywhereCallout(null); // Force a null input
    Test.stopTest();
}

static testMethod void testCalloutToAnywhere_InvalidParams() {
    Test.startTest();
    CalloutAndInsertAnywhere.calloutToAnywhere(null, null, null, null, null); // Force invalid parameters
    Test.stopTest();
}
@isTest
static void testCreateAndInsertLog_DirectCall() {
    Test.startTest();
    CalloutAndInsertAnywhere.createAndInsertLog(
        'TestMethod',
        '{"test":"request"}',
        '{"test":"response"}',
        'TestType',
        'TestClass',
        'Success',
        '200',
        null
    );
    Test.stopTest();

    List<Integration_Log__c> logs = [SELECT Id, Method__c FROM Integration_Log__c WHERE Method__c = 'TestMethod'];
    System.assertEquals(1, logs.size(), 'Log should be inserted.');
}

}