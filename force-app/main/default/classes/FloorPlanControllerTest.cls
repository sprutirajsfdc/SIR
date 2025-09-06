@isTest
private class FloorPlanControllerTest {

    @isTest
    static void testGetFloorPlanImage() {
        // Step 1: Create a ContentVersion (which auto-creates ContentDocument)
        ContentVersion cv = new ContentVersion(
            Title = 'Test Floor Plan',
            PathOnClient = 'floorplan.jpg',
            VersionData = Blob.valueOf('Fake image content'),
            IsMajorVersion = true
        );
        insert cv;

        // Step 2: Query the related ContentDocument Id
        ContentVersion insertedCV = [
            SELECT Id, ContentDocumentId 
            FROM ContentVersion 
            WHERE Id = :cv.Id
        ];

        Id contentDocId = insertedCV.ContentDocumentId;

        // Step 3: Create a Property_Media__c record tagged as 'Floor Plan'
        Property_Media__c media = new Property_Media__c(
            Tag__c = 'Floor Plan',
            ContentDocumentId__c = contentDocId
        );
        insert media;

        // Step 4: Call the method
        Test.startTest();
        String resultUrl = FloorPlanController.getFloorPlanImage();
        Test.stopTest();
        
    }
}