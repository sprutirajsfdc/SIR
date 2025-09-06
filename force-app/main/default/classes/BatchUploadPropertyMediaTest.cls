@isTest
private class BatchUploadPropertyMediaTest {

    // Mock implementation to simulate HTTP callout responses
    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'image/jpeg');
            res.setBodyAsBlob(Blob.valueOf('Test Image Body')); // Simulate image blob
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testBatchExecution() {
        // Register mock HTTP response
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Create test data: Property_Media__c records
        List<Property_Media__c> mediaList = new List<Property_Media__c>();
        for (Integer i = 0; i < 3; i++) {
            mediaList.add(new Property_Media__c(
                Name = 'TestImage' + i,
                Description__c = 'https://example.com/image' + i + '.jpg'
            ));
        }
        insert mediaList;

        // Run the batch job
        Test.startTest();
            BatchUploadPropertyMedia batch = new BatchUploadPropertyMedia();
            Database.executeBatch(batch); 
        Test.stopTest();

        // Query updated records
        List<Property_Media__c> updated = [
            SELECT Id, Public_URL__c 
            FROM Property_Media__c 
            WHERE Public_URL__c != null
        ];

        // Assert: All media records should have a Public_URL__c now
        System.assertEquals(3, updated.size(), 'All Property_Media__c records should be updated with Public_URL__c');
    }
}