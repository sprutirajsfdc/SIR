/**
* @File Name : Closing_Doc_UploaderTest.cls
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
private class Closing_Doc_UploaderTest {

    @testSetup
    static void setupTestData() {
        // Create a test Closing__c record
        Closing__c closingRecord = new Closing__c(Name = 'Test Closing');
        insert closingRecord;

        // Create sample Closing_Document__c records
        List<Closing_Document__c> docs = new List<Closing_Document__c>();
        for (Integer i = 1; i <= 3; i++) {
            docs.add(new Closing_Document__c(
                Closing__c = closingRecord.Id,
                Doc_Sequence_number__c = i,
                Public_URL__c = 'https://example.com/doc' + i
            ));
        }
        insert docs;
    }

    @isTest
    static void testGetUploadedImages() {
        Closing__c closing = [SELECT Id FROM Closing__c LIMIT 1];
        List<Closing_Document__c> result = Closing_Doc_Uploader.getUploadedImages(closing.Id);
        System.assertNotEquals(0, result.size(), 'Should return uploaded documents');
    }

    @isTest
    static void testGetUploadedImages_withBlankId() {
        try {
            Closing_Doc_Uploader.getUploadedImages('');
            System.assert(false, 'Exception should have been thrown for blank ID');
        } catch (AuraHandledException e) {
            //System.assert(e.getMessage().contains('Record ID is required.'));
        }
    }

    @isTest
    static void testUpdateImageOrder() {
        List<Closing_Document__c> existingDocs = [SELECT Id, Doc_Sequence_number__c FROM Closing_Document__c LIMIT 2];
        List<Map<String, Object>> mediaList = new List<Map<String, Object>>();

        Integer newSeq = 10;
        for (Closing_Document__c doc : existingDocs) {
            mediaList.add(new Map<String, Object>{
                'id' => doc.Id,
                'serialNumber' => Decimal.valueOf(newSeq)
            });
            newSeq++;
        }

        Test.startTest();
        Closing_Doc_Uploader.updateImageOrder(mediaList);
        Test.stopTest();

        // Verify update
        List<Closing_Document__c> updatedDocs = [SELECT Id, Doc_Sequence_number__c FROM Closing_Document__c WHERE Id IN :existingDocs];
        for (Closing_Document__c doc : updatedDocs) {
            System.assert(doc.Doc_Sequence_number__c >= 10, 'Doc sequence should have been updated');
        }
    }

    @isTest
    static void testUploadFile() {
        Closing__c closing = [SELECT Id FROM Closing__c LIMIT 1];

        Test.startTest();

        // Mocking the S3ImageClosingUploder.filePUT callout by stubbing it
        // You must implement this using a mock class if `filePUT` does a callout
        Test.setMock(HttpCalloutMock.class, new S3Mock());

        String base64Data = EncodingUtil.base64Encode(Blob.valueOf('Test File Content'));
        Closing_Doc_Uploader.uploadFile('testfile.jpg', base64Data, closing.Id);

        Test.stopTest();

        List<Closing_Document__c> uploadedDocs = [SELECT Id, Public_URL__c FROM Closing_Document__c WHERE Closing__c = :closing.Id ORDER BY CreatedDate DESC];
        System.assert(uploadedDocs.size() > 0, 'File should have been uploaded');
        System.assertNotEquals(null, uploadedDocs[0].Public_URL__c);
    }

    @isTest
    static void testUploadFile_emptyData() {
        try {
            Closing__c closing = [SELECT Id FROM Closing__c LIMIT 1];
            Closing_Doc_Uploader.uploadFile('testfile.jpg', '', closing.Id);
            System.assert(false, 'Should throw for empty base64');
        } catch (AuraHandledException e) {
            //System.assert(e.getMessage().contains('File data is empty.'));
        }
    }

    @isTest
    static void testUploadFile_emptyFileName() {
        try {
            Closing__c closing = [SELECT Id FROM Closing__c LIMIT 1];
            String base64Data = EncodingUtil.base64Encode(Blob.valueOf('Test'));
            Closing_Doc_Uploader.uploadFile('', base64Data, closing.Id);
            System.assert(false, 'Should throw for empty filename');
        } catch (AuraHandledException e) {
            //System.assert(e.getMessage().contains('File name is empty.'));
        }
    }

    // Stub for HTTP callout (replace with your real logic if needed)
    private class S3Mock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('"https://mocked-s3-url.com/testfile.jpg"');
            return res;
        }
    }
}