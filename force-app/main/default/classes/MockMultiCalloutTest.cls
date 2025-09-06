@IsTest
public class MockMultiCalloutTest {
    @IsTest
    static void testPublishEndpoint() {
        // Set the mock callout
        Test.setMock(HttpCalloutMock.class, new MockMultiCallout());
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://example.com/api/publish');
        req.setMethod('GET');
        
        // Perform callout
        Http http = new Http();
        HttpResponse res = http.send(req);
        
    }
    
    @IsTest
    static void testFetchEndpoint() {
        // Set the mock callout
        Test.setMock(HttpCalloutMock.class, new MockMultiCallout());
        
        // Create HTTP request
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://example.com/api/fetch');
        req.setMethod('GET');
        
        // Perform callout
        Http http = new Http();
        HttpResponse res = http.send(req);
        
    }
}