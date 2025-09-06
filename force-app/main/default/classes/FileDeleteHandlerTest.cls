@isTest
private class FileDeleteHandlerTest {

    @testSetup
    static void setupTestData() {
        // Step 1: Create a Property__c record
        Property__c testProperty = new Property__c(Name = 'Test Property');
        insert testProperty;

        // Step 2: Create a Listing__c record
        Listing__c testListing = new Listing__c(Name = 'Test Listing', Property__c = testProperty.Id);
        insert testListing;

        // Step 3: Create a ContentVersion (file)
        ContentVersion cv = new ContentVersion();
        cv.Title = 'Test File';
        cv.PathOnClient = 'TestFile.png';
        cv.VersionData = Blob.valueOf('Sample File Data');
        insert cv;

        // Get ContentDocumentId
        Id contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;

        // Step 4: Create Property_Media__c linked to Property__c and ContentDocument
        Property_Media__c media = new Property_Media__c();
        media.Property__c = testProperty.Id;
        media.Listing__c = testListing.Id;
        media.Name = 'Test Media';
        media.Sort_On_Website__c = 1;
        media.ContentDocumentId__c = contentDocumentId;
        insert media;
    }

    @isTest
    static void testHandleFileDelete() {
        // Step 1: Retrieve test data
        Property__c testProperty = [SELECT Id FROM Property__c LIMIT 1];
        Listing__c testListing = [SELECT Id FROM Listing__c LIMIT 1];
        Property_Media__c media = [SELECT Id, ContentDocumentId__c FROM Property_Media__c LIMIT 1];

        // Ensure initial data exists
        System.assertNotEquals(null, testProperty, 'Test Property record not found');
        System.assertNotEquals(null, testListing, 'Test Listing record not found');
        System.assertNotEquals(null, media, 'Test Property_Media__c record not found');

        Id contentDocumentId = media.ContentDocumentId__c;

        // Step 2: Call handleFileDelete
        Test.startTest();
        FileDeleteHandler.handleFileDelete(new List<Id>{contentDocumentId});
        Test.stopTest();

        // Step 3: Validate Property_Media__c deletion
        Integer mediaCount = [SELECT COUNT() FROM Property_Media__c WHERE ContentDocumentId__c = :contentDocumentId];
        System.assertEquals(0, mediaCount, 'Property_Media__c record was not deleted');

        // Step 4: Validate Property__c deletion (if no media remains)
        Integer remainingPropertyCount = [SELECT COUNT() FROM Property__c WHERE Id = :testProperty.Id];
        System.assertEquals(0, remainingPropertyCount, 'Property__c record was not deleted');

        // Step 5: Validate ContentDocument deletion
        Integer contentDocCount = [SELECT COUNT() FROM ContentDocument WHERE Id = :contentDocumentId];
        System.assertEquals(0, contentDocCount, 'ContentDocument was not deleted');
    }

    @isTest
    static void testHandleFileDeleteWithMultipleMedia() {
        // Step 1: Retrieve test property
        Property__c testProperty = [SELECT Id FROM Property__c LIMIT 1];

        // Step 2: Create a second ContentVersion and Property_Media__c record
        ContentVersion cv2 = new ContentVersion();
        cv2.Title = 'Test File 2';
        cv2.PathOnClient = 'TestFile2.png';
        cv2.VersionData = Blob.valueOf('Another Sample File');
        insert cv2;

        Id contentDocumentId2 = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv2.Id].ContentDocumentId;

        Property_Media__c media2 = new Property_Media__c();
        media2.Property__c = testProperty.Id;
        media2.Name = 'Test Media 2';
        media2.Sort_On_Website__c = 2;
        media2.ContentDocumentId__c = contentDocumentId2;
        insert media2;

        // Step 3: Get both media records
        List<Property_Media__c> mediaRecords = [SELECT Id, ContentDocumentId__c FROM Property_Media__c WHERE Property__c = :testProperty.Id];
        System.assertEquals(2, mediaRecords.size(), 'Both media records should exist');

        // Step 4: Delete only one media file
        Test.startTest();
        FileDeleteHandler.handleFileDelete(new List<Id>{mediaRecords[0].ContentDocumentId__c});
        Test.stopTest();

        // Step 5: Validate that one media record remains
        Integer remainingMediaCount = [SELECT COUNT() FROM Property_Media__c WHERE Property__c = :testProperty.Id];
        System.assertEquals(1, remainingMediaCount, 'One Property_Media__c record should still exist');

        // Step 6: Ensure Property__c was not deleted
        Integer remainingPropertyCount = [SELECT COUNT() FROM Property__c WHERE Id = :testProperty.Id];
        System.assertEquals(1, remainingPropertyCount, 'Property__c should not be deleted while media exists');
    }
}