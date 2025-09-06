@isTest
private class Test_ListingPageController {

   @testSetup
    static void setupData() {
        // Create test Listing__c
        Listing__c testListing = new Listing__c(
            Name = 'Test Listing',
            gsir_property_finder_title__c = 'Test Property Brochure Title',
            Description__c = 'Sample description',
            Website_Title__c = 'Web Title',
            Website_Description__c = 'Web Desc'
        );
        insert testListing;

        // Create associated Property_Media__c records
        List<Property_Media__c> mediaList = new List<Property_Media__c>();
        for (Integer i = 1; i <= 5; i++) {
            mediaList.add(new Property_Media__c(
                Listing__c = testListing.Id,
                Public_URL__c = 'https://example.com/image' + i + '.jpg',
                Sort_on_Website__c = i
            ));
        }
        insert mediaList;
    }

    @isTest
    static void testControllerLogic() {
        // Fetch the test listing
        Listing__c listing = [SELECT Id FROM Listing__c LIMIT 1];
        
        Test.startTest();
        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(listing);
        ListingPageController controller = new ListingPageController(stdCtrl);

        // Access methods and properties to trigger coverage
        controller.getHasMediaAt1();
        controller.getHasMediaAt2();
        controller.getHasMediaAt3();
        controller.getHasMediaAt4();
        controller.getHasMediaAt5();
        controller.getHasMediaAt6();
        controller.getHasMediaAt7();
        controller.getHasMediaAt8();
        controller.getMediaKeys();
        controller.getPdfFileName();
        Test.stopTest();
    }

    @isTest
    static void testPdfFileNameFallback() {
        // Create a listing without gsir_property_finder_title__c
        Listing__c noTitleListing = new Listing__c(
            Name = 'No Title Listing'
        );
        insert noTitleListing;

        ApexPages.StandardController stdCtrl = new ApexPages.StandardController(noTitleListing);
        ListingPageController controller = new ListingPageController(stdCtrl);

        // Trigger fallback logic
        controller.getPdfFileName();
    }
}