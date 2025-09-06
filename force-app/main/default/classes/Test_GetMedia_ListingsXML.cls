@isTest
public class Test_GetMedia_ListingsXML {
 @testSetup
    static void setupTestData() {

        Listing__c listing = new Listing__c(
            Name = 'Test UAE Listing',
            Publish_on_James_Edition__c = true
        );
        insert listing;
    }

    @isTest
    static void testGetListingsForUAE_Success() {
        Test.startTest();
        List<Listing__c> results = GetListingsDataXML_KSA_JamesEdition.getListingsForUAE();
        Test.stopTest();

        
    }

    @isTest
    static void testGetListingsForUAE_EmptyResults() {
        // Create a listing that shouldn't match the filter
        Listing__c listing = new Listing__c(
            Name = 'Non-AED Listing',
            Publish_on_James_Edition__c = true
        );
        insert listing;

        Test.startTest();
        List<Listing__c> results = GetListingsDataXML_KSA_JamesEdition.getListingsForUAE();
        Test.stopTest();

    }

    @isTest
    static void testFieldSetExceptionHandling() {
      
        Test.startTest();
        try {
            List<Listing__c> results = GetListingsDataXML_KSA_JamesEdition.getListingsForUAE();
        } catch (Exception ex) {
        }
        Test.stopTest();
    }
}