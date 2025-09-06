@isTest
public class ListingPageControllerTest {

    @isTest
    static void testControllerWithMedia() {
        // Create test Listing__c record
        Listing__c testListing = new Listing__c(
            Name = 'Test Listing',
            Title_Arabic__c = 'عنوان',
            Description__c = 'Test Description',
            DescriptionArabic__c = 'وصف',
            Bedrooms__c = 3,
            Bathrooms__c = 2
        );
        insert testListing;

        // Create related Property_Media__c records (3 images)
        List<Property_Media__c> mediaList = new List<Property_Media__c>();
        for (Integer i = 1; i <= 3; i++) {
            mediaList.add(new Property_Media__c(
                Listing__c = testListing.Id,
                Public_URL__c = 'http://example.com/image' + i,
                Sort_on_Website__c = i
            ));
        }
        insert mediaList;

        // Instantiate the controllers
        ApexPages.StandardController stdController = new ApexPages.StandardController(testListing);
        ListingPageController controller = new ListingPageController(stdController);

        // Basic asserts
        System.assertNotEquals(null, controller.listing, 'Listing should be initialized');
        System.assertEquals(3, controller.mediaBySort.size(), 'Should have 3 media entries');
        System.assertEquals(true, controller.showImageWarning, 'Should show warning because less than 10 images');
        System.assertEquals(3, controller.mediaCount, 'Media count should be 3');

        // Assert that hasMediaAtX getters return true for existing media and false for others
        System.assert(controller.getHasMediaAt1(), 'Has media at 1');
        System.assert(controller.getHasMediaAt2(), 'Has media at 2');
        System.assert(controller.getHasMediaAt3(), 'Has media at 3');
        System.assert(!controller.getHasMediaAt4(), 'No media at 4');
        System.assert(!controller.getHasMediaAt5(), 'No media at 5');
        System.assert(!controller.getHasMediaAt6(), 'No media at 6');
        System.assert(!controller.getHasMediaAt7(), 'No media at 7');
        System.assert(!controller.getHasMediaAt8(), 'No media at 8');
    }

    @isTest
    static void testControllerWithoutMedia() {
        // Create test Listing__c record without any media
        Listing__c testListing = new Listing__c(
            Name = 'Test Listing 2',
            Title_Arabic__c = 'عنوان 2',
            Description__c = 'Test Description 2',
            DescriptionArabic__c = 'وصف 2',
            Bedrooms__c = 4,
            Bathrooms__c = 3
        );
        insert testListing;

        ApexPages.StandardController stdController = new ApexPages.StandardController(testListing);
        ListingPageController controller = new ListingPageController(stdController);

        // Asserts for no media
        System.assertEquals(0, controller.mediaBySort.size(), 'No media should be present');
        System.assertEquals(true, controller.showImageWarning, 'Should show warning because no images');
        System.assertEquals(0, controller.mediaCount, 'Media count should be 0');

        // All hasMediaAtX should be false
        System.assert(!controller.getHasMediaAt1(), 'No media at 1');
        System.assert(!controller.getHasMediaAt2(), 'No media at 2');
        System.assert(!controller.getHasMediaAt3(), 'No media at 3');
        System.assert(!controller.getHasMediaAt4(), 'No media at 4');
        System.assert(!controller.getHasMediaAt5(), 'No media at 5');
        System.assert(!controller.getHasMediaAt6(), 'No media at 6');
        System.assert(!controller.getHasMediaAt7(), 'No media at 7');
        System.assert(!controller.getHasMediaAt8(), 'No media at 8');
    }

    @isTest
    static void testControllerWithExactly10Media() {
        // Create test Listing__c record
        Listing__c testListing = new Listing__c(
            Name = 'Test Listing 3',
            Title_Arabic__c = 'عنوان 3',
            Description__c = 'Test Description 3',
            DescriptionArabic__c = 'وصف 3',
            Bedrooms__c = 5,
            Bathrooms__c = 4
        );
        insert testListing;

        // Create exactly 10 media records
        List<Property_Media__c> mediaList = new List<Property_Media__c>();
        for (Integer i = 1; i <= 10; i++) {
            mediaList.add(new Property_Media__c(
                Listing__c = testListing.Id,
                Public_URL__c = 'http://example.com/image' + i,
                Sort_on_Website__c = i
            ));
        }
        insert mediaList;

        ApexPages.StandardController stdController = new ApexPages.StandardController(testListing);
        ListingPageController controller = new ListingPageController(stdController);

        System.assertEquals(10, controller.mediaBySort.size(), 'Should have 10 media entries');
        System.assertEquals(false, controller.showImageWarning, 'Should NOT show warning because 10 images');
        System.assertEquals(10, controller.mediaCount, 'Media count should be 10');

        // Check media presence for all 8 getters (1 to 8)
        for (Integer i = 1; i <= 8; i++) {
            // Dynamically call getter via method reflection not possible in Apex, so manually check
            Boolean hasMedia = false;
            switch on i {
                when 1 { hasMedia = controller.getHasMediaAt1(); }
                when 2 { hasMedia = controller.getHasMediaAt2(); }
                when 3 { hasMedia = controller.getHasMediaAt3(); }
                when 4 { hasMedia = controller.getHasMediaAt4(); }
                when 5 { hasMedia = controller.getHasMediaAt5(); }
                when 6 { hasMedia = controller.getHasMediaAt6(); }
                when 7 { hasMedia = controller.getHasMediaAt7(); }
                when 8 { hasMedia = controller.getHasMediaAt8(); }
            }
            System.assert(hasMedia, 'Should have media at ' + i);
        }
    }
}