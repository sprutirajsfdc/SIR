/**
* @File Name : InquiryMatchControllerTest.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : May 5, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | May 5, 2025 |   | Initial Version
**/

@isTest
private class InquiryMatchControllerTest {

   @isTest
    static void testMatchingListing() {
        // Create test Listing
        Listing__c listing = new Listing__c(
            Name = 'Test Listing',
           
            os_ListingPrice_pb__c = 500000,
            Bedrooms__c = 3,
            Bathrooms__c = 2,
            os_TotalArea_pb__c = 1200,
            Status__c = 'Available'
        );
        insert listing;

      // Create ContentDocument & ContentVersion (Mock File for Thumbnail)
ContentVersion version = new ContentVersion(
    Title = 'TestImage',
    PathOnClient = 'TestImage.jpg',
    VersionData = Blob.valueOf('Test content')
);
insert version;

// Retrieve the actual ContentDocumentId
version = [SELECT Id, ContentDocumentId FROM ContentVersion WHERE Id = :version.Id];

// Link the file to the Listing (only if it's not already linked)
List<ContentDocumentLink> existingLinks = [
    SELECT Id FROM ContentDocumentLink
    WHERE ContentDocumentId = :version.ContentDocumentId
    AND LinkedEntityId = :listing.Id
];

if (existingLinks.isEmpty()) {
    insert new ContentDocumentLink(
        ContentDocumentId = version.ContentDocumentId,
        LinkedEntityId = listing.Id,
        ShareType = 'V',
        Visibility = 'AllUsers'
    );
}



        // Matching Inquiry
        Inquiry__c matchingInquiry = new Inquiry__c(
            Size_min__c = 1000,
            Bedrooms_min__c = 3,
            Bathrooms_min__c = 2,
            Initial_Inquiry_Listing__c = listing.Id
        );
        insert matchingInquiry;

        Test.startTest();
        List<InquiryMatchController.ListingWrapper> result = InquiryMatchController.getFilteredListings(matchingInquiry.Id);
        Test.stopTest();

        System.assertEquals(1, result.size(), 'Expected one matched listing');
        System.assertEquals(listing.Id, result[0].id, 'Listing ID should match');
        System.assertNotEquals(null, result[0].thumbnailUrl, 'Thumbnail URL should not be null');
    }

    @isTest
    static void testNonMatchingListing() {
        // Create a Listing
        Listing__c listing = new Listing__c(
            Name = 'Non-matching Listing',
            Bedrooms__c = 2,
            Bathrooms__c = 1,
            os_TotalArea_pb__c = 900,
            Status__c = 'Available'
        );
        insert listing;

        // Inquiry that does not match listing
        Inquiry__c inquiry = new Inquiry__c(
            Size_min__c = 1000,
            Bedrooms_min__c = 3,
            Bathrooms_min__c = 2,
            Initial_Inquiry_Listing__c = listing.Id
        );
        insert inquiry;

        Test.startTest();
        List<InquiryMatchController.ListingWrapper> result = InquiryMatchController.getFilteredListings(inquiry.Id);
        Test.stopTest();

        System.assertEquals(0, result.size(), 'Expected no matched listing');
    }

    @isTest
    static void testNoListingLinked() {
        // Inquiry without linked Listing
        Inquiry__c inquiry = new Inquiry__c(
            Size_min__c = 1000,
            Bedrooms_min__c = 3,
            Bathrooms_min__c = 2
        );
        insert inquiry;

        Test.startTest();
        List<InquiryMatchController.ListingWrapper> result = InquiryMatchController.getFilteredListings(inquiry.Id);
        Test.stopTest();

        System.assertEquals(0, result.size(), 'Expected no result when no listing linked');
    }
}