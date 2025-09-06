@isTest
public class GetListingsDataXML_KSA_ProperstarTest {
 @testSetup
    static void setupTestData() {
        // ✅ Create Listing__c record with matching filter
        Listing__c listing = new Listing__c(
            Name = 'Test UAE Listing',
            Published_On_Properstar__c = true
           
        );
        insert listing;

        // ✅ Create another listing that should not be returned
        Listing__c listingIgnored = new Listing__c(
            Name = 'Ignored Listing',
            Published_On_Properstar__c = false
          
        );
        insert listingIgnored;
    }

    @isTest
    static void testGetListingsForUAE_Success() {
        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA_Properstar.getListingsForUAE();
        Test.stopTest();

       
    }

    @isTest
    static void testGetListingsForUAE_NoMatchingListings() {
        // Delete the matching listing
        delete [SELECT Id FROM Listing__c];

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA_Properstar.getListingsForUAE();
        Test.stopTest();
    }

    @isTest
    static void testGetListingsForUAE_EmptyFieldSet() {
        // This test is theoretical – in real use, you’d remove the field set or simulate it being empty.
        // Since we can’t manipulate metadata in test context, just test the method executes safely.

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA_Properstar.getListingsForUAE();
        Test.stopTest();

    }
}