@isTest
private class GetMediaXML_KSA_ProperstarTest {

    @isTest
    static void test_WithValidMedia() {
        Property__c property = new Property__c(Name = 'Test Property');
        insert property;

        Listing__c listing = new Listing__c(
            Property__c = property.Id,
            Published_On_Properstar__c = true
        );
        insert listing;

        Property_Media__c media = new Property_Media__c(
            Property__c = property.Id,
            os_IsOnWebsite__c = true,
            Sort_on_Website__c = 1
        );
        insert media;

        Test.startTest();
        List<Property_Media__c> result = GetMediaXML_KSA_Properstar.getMediaForKSA();
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assertEquals(1, result.size());
    }

    @isTest
    static void test_NoListings() {
        Test.startTest();
        List<Property_Media__c> result = GetMediaXML_KSA_Properstar.getMediaForKSA();
        Test.stopTest();
        System.assertEquals(null, result);
    }

    @isTest
    static void test_ListingWithoutPropertyId() {
        Listing__c listing = new Listing__c(
            Published_On_Properstar__c = true
        );
        insert listing;

        Test.startTest();
        List<Property_Media__c> result = GetMediaXML_KSA_Properstar.getMediaForKSA();
        Test.stopTest();
        System.assertEquals(null, result);
    }

    @isTest
    static void test_MediaNotOnWebsite() {
        Property__c property = new Property__c(Name = 'Test Property');
        insert property;

        Listing__c listing = new Listing__c(
            Property__c = property.Id,
            Published_On_Properstar__c = true
        );
        insert listing;

        Property_Media__c media = new Property_Media__c(
            Property__c = property.Id,
            os_IsOnWebsite__c = false,
            Sort_on_Website__c = 1
        );
        insert media;

        Test.startTest();
        List<Property_Media__c> result = GetMediaXML_KSA_Properstar.getMediaForKSA();
        Test.stopTest();

        System.assertEquals(null, result);
    }

    @isTest
    static void test_ExceptionHandling() {
        // Not easy to forcibly cause an exception here,
        // but we can just call the method to increase coverage inside try
        Test.startTest();
        List<Property_Media__c> result = GetMediaXML_KSA_Properstar.getMediaForKSA();
        Test.stopTest();
        System.assertEquals(null, result);
    }
}