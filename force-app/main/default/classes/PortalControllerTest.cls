@isTest
public class PortalControllerTest {

    @testSetup
    static void setupTestData() {
        // Insert a custom portal
        Portals_Custom__c portal = new Portals_Custom__c(
            Name = 'KSA Website',
            isActive__c = true,
            Allowed_for_Regions__c = 'Saudi Arabia'
        );
        insert portal;

        // Insert Listing with region
        Listing__c listing = new Listing__c(
            Name = 'Test Listing',
            Listing_Region__c = 'Saudi Listing'
        );
        insert listing;

        // Insert a Property for Listing
        Property__c prop = new Property__c(Name = 'Test Property');
        insert prop;

        listing.Property__c = prop.Id;
        update listing;

        // Insert Property Media
        Property_Media__c media = new Property_Media__c(
            Property__c = prop.Id,
            Sort_on_Portal_Feed__c = '1'
        );
        insert media;
    }

    @isTest
    static void testGetPortalsByRegion() {
        Listing__c testListing = [SELECT Id FROM Listing__c LIMIT 1];
        Test.startTest();
        List<PortalController.PortalDTO> portals = PortalController.getPortalsByRegion(testListing.Id);
        Test.stopTest();
        System.assert(!portals.isEmpty(), 'Portals should be returned for Saudi Listing region');
    }

    @isTest
    static void testUpdatePortal() {
        Portals_Custom__c portal = [SELECT Id FROM Portals_Custom__c LIMIT 1];
        Test.startTest();
        String result = PortalController.updatePortal(portal.Id, 'Updated Name', false);
        Test.stopTest();
        System.assertEquals('Success: Portal updated successfully', result);
    }

    @isTest
    static void testUpdateListingStatus_Publish() {
        Listing__c listing = [SELECT Id FROM Listing__c LIMIT 1];
        Test.startTest();
        PortalController.updateListingStatus(listing.Id, 'KSA Website', true, null); // publish
        Test.stopTest();

        listing = [SELECT Publish_on_KSA_Website__c, Published_Date_KSA_Website__c FROM Listing__c WHERE Id = :listing.Id];
        System.assertEquals(true, listing.Publish_on_KSA_Website__c);
        System.assertNotEquals(null, listing.Published_Date_KSA_Website__c);
    }

    @isTest
    static void testUpdateListingStatus_Unpublish() {
        Listing__c listing = [SELECT Id FROM Listing__c LIMIT 1];
        Test.startTest();
        PortalController.updateListingStatus(listing.Id, 'KSA Website', false, null); // unpublish
        Test.stopTest();

        listing = [SELECT Publish_on_KSA_Website__c, Withdrawn_Date_KSA_Website__c FROM Listing__c WHERE Id = :listing.Id];
        System.assertEquals(false, listing.Publish_on_KSA_Website__c);
        System.assertNotEquals(null, listing.Withdrawn_Date_KSA_Website__c);
    }

    @isTest
    static void testFetchListings() {
        Listing__c listing = [SELECT Id FROM Listing__c LIMIT 1];
        Test.startTest();
        Listing__c result = PortalController.fetchListings(listing.Id);
        Test.stopTest();
        System.assertEquals(listing.Id, result.Id);
    }

    @isTest
    static void testFetchPropertyMedia_WithMedia() {
        Listing__c listing = [SELECT Id FROM Listing__c WHERE Property__c != null LIMIT 1];
        Test.startTest();
        String result = PortalController.fetchPropertyMedia(listing.Id);
        Test.stopTest();
        System.assertEquals('Listing has media', result);
    }

    @isTest
    static void testFetchPropertyMedia_WithoutMedia() {
        // Insert new property and listing without media
        Property__c prop = new Property__c(Name = 'Empty Property');
        insert prop;

        Listing__c listing = new Listing__c(Name = 'Empty Listing', Listing_Region__c = 'Saudi Listing', Property__c = prop.Id);
        insert listing;

        Test.startTest();
        String result = PortalController.fetchPropertyMedia(listing.Id);
        Test.stopTest();
        System.assertEquals('Please upload images before proceeding to publish.', result);
    }
}