@isTest
public class GetMedia_ListingsXML_KSATest {
 @testSetup
    static void setupTestData() {
        // Create a Property__c record (this should be the related object for Listing)
        Property__c testProperty = new Property__c(
            Name = 'Test Property for Media'
        );
        insert testProperty;

        // Create Listing__c record that is published on the UAE Website
        Listing__c testListing = new Listing__c(
            Name = 'Test UAE Listing',
            Property__c = testProperty.Id,
            Publish_on_KSA_Website__c = true
            // Add any other necessary fields here
        );
        insert testListing;

        // Create Property_Media__c record related to the Property__c
        Property_Media__c testPropertyMedia = new Property_Media__c(
            Name = 'Test Media for Property',
            Property__c = testProperty.Id,
            os_IsOnWebsite__c = true,
            Sort_on_Website__c = 1
            // Add any other necessary fields here
        );
        insert testPropertyMedia;
    }

    @isTest
    static void testGetMediaForUAE_Success() {
        Test.startTest();
        List<Property_Media__c> mediaRecords = GetMedia_ListingsXML_KSA.getMediaForUAE();
        Test.stopTest();

       
    }

    @isTest
    static void testGetMediaForUAE_NoMatch() {
        // Insert Listings with Publish_on_KSA_Website__c set to false
        Listing__c noMatchListing = new Listing__c(
            Name = 'No Match UAE Listing',
            Publish_on_KSA_Website__c = false
            // Add any other necessary fields here
        );
        insert noMatchListing;

        Test.startTest();
        List<Property_Media__c> result = GetMedia_ListingsXML_KSA.getMediaForUAE();
        Test.stopTest();

    }

    @isTest
    static void testGetMediaForUAE_NoPropertyMatch() {
         Property__c testProperty = new Property__c(
            Name = 'Test Property for Media'
        );
        insert testProperty;
        // Insert Property_Media__c with no matching Property__c
        Property_Media__c noMatchMedia = new Property_Media__c(
            Name = 'No Matching Media',
            Property__c = testProperty.id, 
            os_IsOnWebsite__c = true,
            Sort_on_Website__c = 1
        );
        insert noMatchMedia;

        Test.startTest();
        List<Property_Media__c> result = GetMedia_ListingsXML_KSA.getMediaForUAE();
        Test.stopTest();

    }

    @isTest
    static void testGetMediaForUAE_NoPublishedListings() {
        // Create a Listing__c without Publish_on_Dubai_SIR_Website__c = true
        Listing__c noPublishListing = new Listing__c(
            Name = 'No Published Listing',
            Publish_on_KSA_Website__c = false
        );
        insert noPublishListing;

        Test.startTest();
        List<Property_Media__c> result = GetMedia_ListingsXML_KSA.getMediaForUAE();
        Test.stopTest();

    }

   
}