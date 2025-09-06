@isTest
private class S3ImageUploaderTest {

    // Mock HTTP callout for S3 PUT
    private class MockS3PutResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/xml');
            res.setBody('<?xml version="1.0" encoding="UTF-8"?><Response><Message>Success</Message></Response>');
            res.setStatusCode(200);
            return res;
        }
    }

    // Mock HTTP callout for failed upload
    private class MockS3FailedResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(403);
            res.setBody('Access Denied');
            return res;
        }
    }

    @isTest
    static void testFilePUT_Success() {
        // Create a mock metadata record (simulate what should exist in org)
        // You would normally use Test.loadData or Metadata API for real metadata testing.
        // Here we assume the org already has it for simplicity.

        // Register callout mock
        Test.setMock(HttpCalloutMock.class, new MockS3PutResponse());

        // Sample inputs
        String recordId = '001XXXXXXXXXXXXXXX';
        String fileName = 'testImage';
        Blob fileBlob = Blob.valueOf('dummy image content');

        // Call method
        Test.startTest();
        String result = S3ImageUploader.filePUT(recordId, fileName, fileBlob);
        Test.stopTest();

        // Assert result is a full S3 URL
        System.assertNotEquals(null, result, 'Result URL should not be null');
        System.assert(result.startsWith('https://my-dubai-real-estate.s3.eu-north-1.amazonaws.com/Listing_s3/testimage.jpeg'));
    }

    @isTest
    static void testFilePUT_Failure() {
        // Register failure callout mock
        Test.setMock(HttpCalloutMock.class, new MockS3FailedResponse());

        String recordId = '001XXXXXXXXXXXXXXX';
        String fileName = 'failedImage';
        Blob fileBlob = Blob.valueOf('bad content');

        Test.startTest();
        String result = S3ImageUploader.filePUT(recordId, fileName, fileBlob);
        Test.stopTest();

        System.assertEquals(null, result, 'Result should be null when upload fails');
    }

    @isTest
    static void testFilePUT_Exception() {
        // Register null mock to simulate no response (simulate exception case)
        Test.setMock(HttpCalloutMock.class, null);

        String recordId = null;
        String fileName = null;
        Blob fileBlob = null;

        Test.startTest();
        String result = S3ImageUploader.filePUT(recordId, fileName, fileBlob);
        Test.stopTest();

        System.assertEquals(null, result, 'Result should be null when exception occurs');
    }
}