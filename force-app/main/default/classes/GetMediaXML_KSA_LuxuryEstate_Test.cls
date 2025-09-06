@isTest
private class GetMediaXML_KSA_LuxuryEstate_Test {

    @testSetup
    static void setupTestData() {
        // Create sample properties
        List<Property__c> properties = new List<Property__c>{
            new Property__c(Name = 'Test Property 1'),
            new Property__c(Name = 'Test Property 2')
        };
        insert properties;

        // Create listings with Publish_on_LuxuryEstate__c true
        List<Listing__c> listings = new List<Listing__c>{
            new Listing__c(Name = 'Listing 1', Property__c = properties[0].Id, Publish_on_LuxuryEstate__c = true),
            new Listing__c(Name = 'Listing 2', Property__c = properties[1].Id, Publish_on_LuxuryEstate__c = true)
        };
        insert listings;

        // Create media for the above properties
        List<Property_Media__c> mediaList = new List<Property_Media__c>{
            new Property_Media__c(Name='Media 1', Property__c = properties[0].Id, os_IsOnWebsite__c = true, Sort_on_Website__c = 1),
            new Property_Media__c(Name='Media 2', Property__c = properties[1].Id, os_IsOnWebsite__c = true, Sort_on_Website__c = 2)
        };
        insert mediaList;
    }

    @isTest
    static void testGetMediaWithResults() {
        Test.startTest();
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        req.httpMethod = 'GET';
        req.requestUri = '/services/apexrest/AllMediaKSA_LuxuryEstate/';
        RestContext.request = req;
        RestContext.response = res;

        List<Property_Media__c> results = GetMediaXML_KSA_LuxuryEstate.getMediaForUAE();
        System.assertNotEquals(null, results, 'Media list should not be null');
        System.assert(!results.isEmpty(), 'Media list should not be empty');
        Test.stopTest();
    }

    @isTest
    static void testGetMediaWithNoListings() {
        // Remove all listings
        delete [SELECT Id FROM Listing__c];

        Test.startTest();
        List<Property_Media__c> results = GetMediaXML_KSA_LuxuryEstate.getMediaForUAE();
        System.assertEquals(null, results, 'Expected null when no listings exist');
        Test.stopTest();
    }

    @isTest
    static void testGetMediaWithNoValidProperties() {
        // Insert listing without property
        insert new Listing__c(Name='Listing No Property', Publish_on_LuxuryEstate__c=true);

        // Delete existing listings with property
        delete [SELECT Id FROM Listing__c WHERE Property__c != null];

        Test.startTest();
        List<Property_Media__c> results = GetMediaXML_KSA_LuxuryEstate.getMediaForUAE();
        System.assertEquals(null, results, 'Expected null when no valid property Ids exist');
        Test.stopTest();
    }
}