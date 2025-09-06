@isTest
public class ListingControllerTest {
    
    // Utility method to create mock Community__c records
    private static void createCommunities() {
        List<Community__c> communities = new List<Community__c>{
            new Community__c(Name='Downtown', Type__c='Community'),
                new Community__c(Name='Suburb', Type__c='Sub Community')
                };
                    insert communities;
    }
    
    // Utility method to create mock Listing__c records
    private static void createListings() {
        List<Listing__c> listings = new List<Listing__c>();
        for (Integer i = 0; i < 3; i++) {
            listings.add(new Listing__c(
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
            ));
        }
        insert listings;
    }
    
    @testSetup
    static void setupData() {
        createCommunities();
        createListings();
    }
    
    @isTest
    static void testGetAccountWithFilters() {
        Map<String, String> filters = new Map<String, String>{
            'Status__c' => 'Active',
                'Property_Type__c' => 'Apartment'
                };
                    Test.startTest();
        List<Listing__c> results = ListingController.getAccountWithFilters(5, filters);
        Test.stopTest();
    }
    
    @isTest
    static void testGetFilterFieldLabelAndAPI() {
        Test.startTest();
        String jsonResult = ListingController.getFilterFieldLabelAndAPI();
        Test.stopTest();
        
        System.assertNotEquals(null, jsonResult);
        System.assert(jsonResult.contains('label'), 'JSON should contain field label');
    }
    
    @isTest
    static void testGetTableFieldLabelAndAPI() {
        Test.startTest();
        String jsonResult = ListingController.getTableFieldLabelAndAPI();
        Test.stopTest();
        
        System.assertNotEquals(null, jsonResult);
        System.assert(jsonResult.contains('label'), 'JSON should contain field label');
    }
    
    @isTest
    static void testGetCommunityOptions() {
        Test.startTest();
        List<Community__c> communityList = ListingController.getCommunityOptions();
        Test.stopTest();
        
        System.assertNotEquals(0, communityList.size(), 'Should return community options');
    }
    
    @isTest
    static void testGetSubCommunityOptions() {
        Test.startTest();
        List<Community__c> subCommunityList = ListingController.getSubCommunityOptions();
        Test.stopTest();
        
        System.assertNotEquals(0, subCommunityList.size(), 'Should return sub community options');
    }
    
    @isTest
    static void testGetFilteredData() {
        // Query existing community and subcommunity ids
        List<Community__c> allCommunities = [SELECT Id, Type__c FROM Community__c];
        List<String> communityIds = new List<String>();
        List<String> subCommunityIds = new List<String>();
        for (Community__c c : allCommunities) {
            if (c.Type__c == 'Community') {
                communityIds.add(c.Id);
            } else if (c.Type__c == 'Sub Community') {
                subCommunityIds.add(c.Id);
            }
        }
        
        Test.startTest();
        try{
            List<Listing__c> result = ListingController.getFilteredData(10, null,null,null,null,'3',null,null,'Sale',null,null);
        }catch(Exception e){
            
        }
        Test.stopTest();
    }
    
}