/**
* @File Name : ListingMediaControllerTest.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : August 17, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 17, 2025 |   | Initial Version
**/

@isTest
public class ListingMediaControllerTest {

    @isTest
    static void testGetMedia_withValidListingId() {
        // Create a test listing
        Listing__c listing = new Listing__c(
            Name = 'Test Listing',
            os_PostalCode_pb__c = '12345',
            Description__c = 'Test description',
            Property_Type__c = 'Apartment',
            Bedrooms__c = 2,
            Bathrooms__c = 1,
            Website_Description__c = 'Website Description',
            gsir_property_finder_title__c = 'Luxury Flat',
            os_TotalArea_pb__c = 1500,
            os_ListingPrice_pb__c = 500000
        );
        insert listing;

        // Create media records
        Property_Media__c media1 = new Property_Media__c(
            Listing__c = listing.Id,
            Tag__c = 'Main',
            Sort_on_Website__c = 1,
            Public_URL__c = 'https://example.com/image1.jpg'
        );

        Property_Media__c media2 = new Property_Media__c(
            Listing__c = listing.Id,
            Tag__c = 'Gallery',
            Sort_on_Website__c = 2,
            Public_URL__c = 'https://example.com/image2.jpg'
        );

        insert new List<Property_Media__c>{ media1, media2 };

        Test.startTest();
        List<Property_Media__c> mediaList = ListingMediaController.getMedia(listing.Id);
        Test.stopTest();

        System.assertEquals(2, mediaList.size(), 'Should return 2 media records');
        System.assertEquals('Main', mediaList[0].Tag__c);
        System.assertEquals('Gallery', mediaList[1].Tag__c);
    }

    @isTest
    static void testGetMedia_withNullListingId() {
        Test.startTest();
        List<Property_Media__c> mediaList = ListingMediaController.getMedia(null);
        Test.stopTest();

        System.assertEquals(0, mediaList.size(), 'Should return empty list for null listingId');
    }

    @isTest
    static void testGetListing_withValidId() {
        // Create a test listing
        Listing__c listing = new Listing__c(
            Name = 'Test Listing',
            os_PostalCode_pb__c = '54321',
            Description__c = 'Another description',
            Property_Type__c = 'House',
            Bedrooms__c = 3,
            Bathrooms__c = 2,
            Website_Description__c = 'Another Web Description',
            gsir_property_finder_title__c = 'Modern Home',
            os_TotalArea_pb__c = 2000,
            os_ListingPrice_pb__c = 750000
        );
        insert listing;

        Test.startTest();
        Listing__c retrieved = ListingMediaController.getListing(listing.Id);
        Test.stopTest();

        System.assertNotEquals(null, retrieved, 'Listing should be retrieved');
        System.assertEquals(listing.Name, retrieved.Name);
        System.assertEquals(listing.os_ListingPrice_pb__c, retrieved.os_ListingPrice_pb__c);
    }

    @isTest
    static void testGetListing_withNullId() {
        Test.startTest();
        Listing__c retrieved = ListingMediaController.getListing(null);
        Test.stopTest();

        System.assertEquals(null, retrieved, 'Should return null for null Id');
    }
}