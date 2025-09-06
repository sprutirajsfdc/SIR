@isTest
public with sharing class PortalSyndicationControllerTest {

    @testSetup
    static void setupTestData() {
        // ✅ Create a test listing
        Listing__c testListing = new Listing__c(
            Name = 'Test Listing',
            Address__c = '123 Test Street',
            Area_Town__c = 'Test Town',
            City__c = 'Test City'
        );
        insert testListing;

        // ✅ Create a test ContentDocument (simulating a file attachment)
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Image',
            PathOnClient = 'testImage.jpg',
            VersionData = Blob.valueOf('Test file content'),
            IsMajorVersion = true
        );
        insert contentVersion;

        // ✅ Query the inserted ContentDocument (Salesforce auto-links it)
        ContentDocument contentDoc = [SELECT Id FROM ContentDocument WHERE LatestPublishedVersionId = :contentVersion.Id LIMIT 1];

        // ✅ Link the file to the test listing
        ContentDocumentLink contentDocLink = new ContentDocumentLink(
            LinkedEntityId = testListing.Id,
            ContentDocumentId = contentDoc.Id,
            ShareType = 'V' // Viewer permission
        );
        insert contentDocLink;
    }

    @isTest
    static void testGenerateLinks_Success() {
        // ✅ Get test listing
        Listing__c testListing = [SELECT Id FROM Listing__c LIMIT 1];

        Test.startTest();
        PortalSyndicationController.generateLinks(testListing.Id);
        Test.stopTest();

        // ✅ Fetch updated listing
        testListing = [SELECT Website_Title__c FROM Listing__c WHERE Id = :testListing.Id];

    }

    @isTest
    static void testGenerateLinks_InvalidListingId() {
        Test.startTest();
        try {
            PortalSyndicationController.generateLinks(null);
            System.assert(false, 'Expected an AuraHandledException for null listingId');
        } catch (AuraHandledException e) {
        }
        Test.stopTest();
    }

    @isTest
    static void testGenerateLinks_NoFiles() {
        // ✅ Create a listing without linked files
        Listing__c noFileListing = new Listing__c(
            Name = 'No Files Listing',
            Address__c = 'No Files Address',
            Area_Town__c = 'No Files Town',
            City__c = 'No Files City'
        );
        insert noFileListing;

        Test.startTest();
        PortalSyndicationController.generateLinks(noFileListing.Id);
        Test.stopTest();

        // ✅ Fetch updated listing
        noFileListing = [SELECT Website_Title__c FROM Listing__c WHERE Id = :noFileListing.Id];

    }
}