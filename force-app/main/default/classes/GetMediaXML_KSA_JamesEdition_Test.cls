@IsTest
public class GetMediaXML_KSA_JamesEdition_Test {
  @IsTest
    static void testGetMediaForUAE_WithData() {
        // Create test data
        Test.startTest();

        // Create Property records
        Property__c property1 = new Property__c(Name = 'Property 1');
        Property__c property2 = new Property__c(Name = 'Property 2');
        insert new List<Property__c>{property1, property2};

        // Create Listing records with the AED currency and publish flag
        Listing__c listing1 = new Listing__c(
            Property__c = property1.Id,
            Publish_on_James_Edition__c = true
        );
        Listing__c listing2 = new Listing__c(
            Property__c = property2.Id,
            Publish_on_James_Edition__c = true
        );
        insert new List<Listing__c>{listing1, listing2};

        // Create Property Media records linked to the above properties
        Property_Media__c media1 = new Property_Media__c(
            Property__c = property1.Id
            
        );
        Property_Media__c media2 = new Property_Media__c(
            Property__c = property2.Id
            
        );
        insert new List<Property_Media__c>{media1, media2};

        // Call the method
        List<Property_Media__c> result = GetMediaXML_KSA_JamesEdition.getMediaForUAE();


        Test.stopTest();
    }

    @IsTest
    static void testGetMediaForUAE_NoListings() {
        Test.startTest();

        // Call the method without creating any Listing or Media records
        List<Property_Media__c> result = GetMediaXML_KSA_JamesEdition.getMediaForUAE();

        // Assertions
        System.assertEquals(null, result, 'Result should be null when no listings exist');

        Test.stopTest();
    }

    @IsTest
    static void testGetMediaForUAE_NoMedia() {
        Test.startTest();

        // Create Property records
        Property__c property1 = new Property__c(Name = 'Property 1');
        insert property1;

        // Create a Listing record with the AED currency and publish flag
        Listing__c listing1 = new Listing__c(
            Property__c = property1.Id,
            Publish_on_James_Edition__c = true
        );
        insert listing1;

        // Call the method without creating any Property Media records
        List<Property_Media__c> result = GetMediaXML_KSA_JamesEdition.getMediaForUAE();

        // Assertions
        System.assertEquals(null, result, 'Result should be null when no media exists');

        Test.stopTest();
    }
     @IsTest
    static void testGetMediaForUAE_WithFieldSet() {
        Test.startTest();

        // Create Property records
        Property__c property1 = new Property__c(Name = 'Property 1');
        insert property1;

        // Create Listing records with the AED currency and publish flag
        Listing__c listing1 = new Listing__c(
            Property__c = property1.Id,
            Publish_on_James_Edition__c = true
        );
        insert listing1;

        // Create Property Media records linked to the above property
        Property_Media__c media1 = new Property_Media__c(
            Property__c = property1.Id
           
        );
        insert media1;

        // Call the method
        List<Property_Media__c> result = GetMediaXML_KSA_JamesEdition.getMediaForUAE();      
        Test.stopTest();
    }
     @IsTest
    static void testGetMediaForUAE_EmptyFieldSet() {
        Test.startTest();
        Property__c property1 = new Property__c(Name = 'Property 1');
        insert property1;

        // Create Listing records with valid data
        Listing__c listing1 = new Listing__c(
            Property__c = property1.Id,
            Publish_on_James_Edition__c = true
        );
        insert listing1;

        // Call the method
        List<Property_Media__c> result = GetMediaXML_KSA_JamesEdition.getMediaForUAE();
        Test.stopTest();
    }

    @IsTest
    static void testGetMediaForUAE_WithValidFieldSet() {
        Test.startTest();

        Property__c property1 = new Property__c(Name = 'Property 1');
        insert property1;

        // Create Listing records with valid data
        Listing__c listing1 = new Listing__c(
            Property__c = property1.Id,
            Publish_on_James_Edition__c = true
        );
        insert listing1;

        // Create Property Media records linked to the above property
        Property_Media__c media1 = new Property_Media__c(
            Property__c = property1.Id
           
        );
        insert media1;

        // Call the method
        List<Property_Media__c> result = GetMediaXML_KSA_JamesEdition.getMediaForUAE();
        Test.stopTest();
    }
}