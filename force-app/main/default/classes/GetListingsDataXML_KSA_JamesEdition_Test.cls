/**
* @File Name : GetListingsDataXML_KSA_JamesEdition_Test.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : June 11, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | June 11, 2025 |   | Initial Version
**/
@isTest
private class GetListingsDataXML_KSA_JamesEdition_Test {

    @testSetup
    static void setupData() {
        List<Listing__c> listings = new List<Listing__c>();

        // Published listing
        listings.add(new Listing__c(
            Name = 'Published JE Listing',
            Publish_on_James_Edition__c = true,
            Status__c = 'Available'
        ));

        // Withdrawn (Sold) listing
        listings.add(new Listing__c(
            Name = 'Withdrawn JE Listing',
            Publish_on_James_Edition__c = false,
            Status__c = 'Sold'
        ));

        // Not matching either condition
        listings.add(new Listing__c(
            Name = 'Other Listing',
            Publish_on_James_Edition__c = false,
            Status__c = 'Available'
        ));

        insert listings;
    }

    @isTest
    static void testPublishedListings() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListingsKSA_JamesEdition/published';
        req.httpMethod = 'GET';
        RestContext.request = req;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA_JamesEdition.getListingsForKSA_JE();
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Expected at least one published listing');
        for (Listing__c l : result) {
            System.assertEquals(true, l.Publish_on_James_Edition__c, 'Expected only listings marked as published');
        }
    }

    @isTest
    static void testWithdrawnListings() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListingsKSA_JamesEdition/withdrawn';
        req.httpMethod = 'GET';
        RestContext.request = req;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA_JamesEdition.getListingsForKSA_JE();
        Test.stopTest();

        System.assertNotEquals(0, result.size(), 'Expected at least one withdrawn listing');
        for (Listing__c l : result) {
            System.assertEquals(false, l.Publish_on_James_Edition__c, 'Expected unpublished listing');
            System.assertEquals('Sold', l.Status__c, 'Expected status to be Sold');
        }
    }

    @isTest
    static void testInvalidPath() {
        RestRequest req = new RestRequest();
        req.requestUri = '/services/apexrest/AllListingsKSA_JamesEdition/invalid';
        req.httpMethod = 'GET';
        RestContext.request = req;

        Test.startTest();
        List<Listing__c> result = GetListingsDataXML_KSA_JamesEdition.getListingsForKSA_JE();
        Test.stopTest();

        System.assertEquals(0, result.size(), 'Expected empty result for invalid path');
    }
}