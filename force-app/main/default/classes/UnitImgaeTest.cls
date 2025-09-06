@isTest
public class UnitImgaeTest {

    @isTest
    static void testUnitImageController() {
        // Step 1: Create related test data
        Project__c project = new Project__c(Name = 'Test Project');
        insert project;

        Unit__c unit = new Unit__c(
            Name = 'Test Unit',
            Unit_Number__c = 'A101',
            CD_Description_pb__c = 'Test Description',
            Amenites_Features__c = 'Pool;Gym;Parking',
            Status__c = 'Available',
            CD_Completion_Date__c = System.today(),
            Project__c = project.Id,
            Unit_Available_From__c = System.today().addDays(30),
            CD_Sales_Price__c = 568933.00
        );
        insert unit;

        // Step 2: Simulate file attachment
        ContentVersion contentVersion = new ContentVersion(
            Title = 'Test Image',
            PathOnClient = 'TestImage.jpg',
            VersionData = Blob.valueOf('Test data'),
            IsMajorVersion = true
        );
        insert contentVersion;

        ContentDocument contentDoc = [
            SELECT Id FROM ContentDocument 
            WHERE LatestPublishedVersionId = :contentVersion.Id 
            LIMIT 1
        ];

        ContentDocumentLink link = new ContentDocumentLink(
            ContentDocumentId = contentDoc.Id,
            LinkedEntityId = unit.Id,
            ShareType = 'V',
            Visibility = 'AllUsers'
        );
        insert link;

        // Step 3: Simulate Visualforce parameter
        Test.startTest();
        ApexPages.currentPage().getParameters().put('propertyId', unit.Id);
        UnitImgae controller = new UnitImgae();
        Test.stopTest();

        // Step 4: Assertions
        System.assertNotEquals(null, controller.property, 'Property should be loaded');
        System.assertNotEquals(null, controller.propertyImages, 'Property images should be initialized');
        System.assert(controller.propertyImages.size() > 0, 'At least one image should be loaded');
        System.assert(controller.amenities.contains('Pool'), 'Amenity should be parsed');
        System.assertNotEquals(null, controller.formattedCompletionDate, 'Completion date should be formatted');
        System.assertNotEquals(null, controller.formattedPropertyAvailableFrom, 'Available date should be formatted');
    }

    @isTest
    static void testWithoutImagesAndAmenities() {
         Project__c project = new Project__c(Name = 'Test Project');
        insert project;
        // Create minimal unit without amenities or attachments
        Unit__c unit = new Unit__c(
            Name = 'Unit No Image or Amenity',
            CD_Sales_Price__c = 100000.00,
            Project__c=project.id,
            Unit_Available_From__c = System.today(),
            CD_Completion_Date__c = System.today()
        );
        insert unit;

        Test.startTest();
        ApexPages.currentPage().getParameters().put('propertyId', unit.Id);
        UnitImgae controller = new UnitImgae();
        Test.stopTest();

        
    }

    @isTest
    static void testFormatIndianCurrencyMethodDirectly() {
        Decimal testAmount = 12345678.9;
        String result = UnitImgae.formatIndianCurrency(testAmount);
        System.assertEquals('SAR 1,23,45,678.90', result, 'Indian format should match');
    }
}