@isTest
public class GetListingsDataXML_KSATest {
 @testSetup
    static void setupTestData() {
        // Create test Listing__c record that will be picked up by the query
        Listing__c testListing = new Listing__c(
            Name = 'Test Dubai Listing',
            Publish_on_KSA_Website__c = true
            // Add any fields from 'UAE_XML_feed_Listing_fields' if required in your org
        );
        insert testListing;
    }

    @isTest
    static void testGetListingsForUAE_Success() {
        Test.startTest();
        List<Listing__c> listings = GetListingsDataXML_KSA.getListingsForUAE();
        Test.stopTest();

        System.assertNotEquals(null, listings, 'Expected some listings to be returned');
        System.assert(listings.size() > 0, 'Expected non-empty listings list');
    }

    @isTest
    static void testGetListingsForUAE_NoMatch() {
        // Insert a Listing__c that won't match the query
        Listing__c noMatch = new Listing__c(
            Name = 'Should Not Show',
            Publish_on_KSA_Website__c = false
        );
        insert noMatch;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA.getListingsForUAE();
        Test.stopTest();

        System.assertNotEquals(null, result, 'Should return the original matching record from testSetup');
    }

  
}