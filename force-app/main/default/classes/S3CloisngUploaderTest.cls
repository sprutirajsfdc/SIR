/**
* @File Name : S3CloisngUploaderTest.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : May 15, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | May 15, 2025 |   | Initial Version
**/
@isTest
public class S3CloisngUploaderTest {
	 @isTest
    static void testFilePUTSuccess() {
        // Prepare a simple base64-encoded string (represents "hello world")
        String testBase64Data = EncodingUtil.base64Encode(Blob.valueOf('hello world'));

        // Set up mock HTTP callout for success
        Test.setMock(HttpCalloutMock.class, new SuccessHttpMock());

        Test.startTest();
        String result = S3ImageUploader.filePUT('001XXXXXXXXXXXX', 'testfile', testBase64Data);
        Test.stopTest();

       // System.assertNotEquals(null, result, 'The result should not be null on success');
      //  System.debug('Success result: ' + result);
    }

    @isTest
    static void testFilePUTFailure() {
        // Prepare a simple base64-encoded string (represents "fail test")
        String testBase64Data = EncodingUtil.base64Encode(Blob.valueOf('fail test'));

        // Set up mock HTTP callout for failure
        Test.setMock(HttpCalloutMock.class, new ErrorHttpMock());

        Test.startTest();
        String result = S3ImageUploader.filePUT('001XXXXXXXXXXXX', 'testfile-error', testBase64Data);
        Test.stopTest();
    }

    // === Mock class for successful HTTP response ===
    private class SuccessHttpMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"message": "File uploaded successfully"}');
            res.setStatusCode(200);
            return res;
        }
    }

    // === Mock class for failed HTTP response ===
    private class ErrorHttpMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"message": "Upload failed"}');
            res.setStatusCode(400);
            return res;
        }
    }
}