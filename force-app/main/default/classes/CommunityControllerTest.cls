@isTest
public class CommunityControllerTest {

    @isTest
    static void testGetAllCommunitiesWithNoType() {
        // Step 1: Create test data (Community__c records)
        List<Community__c> communities = new List<Community__c>();

        communities.add(new Community__c(Name = 'Community 1', Type__c = 'Type A'));
        communities.add(new Community__c(Name = 'Community 2', Type__c = 'Type B'));
        communities.add(new Community__c(Name = 'Community 3', Type__c = 'Type A'));

        // Insert the communities
        insert communities;

        // Step 2: Call the method with null/empty type
        Test.startTest();
        List<Community__c> result = CommunityController.getAllCommunities(null); // Pass null or empty string
        Test.stopTest();

        // Step 3: Verify the results
        System.assertEquals(3, result.size(), 'All communities should be returned when no type is selected.');
    }

    @isTest
    static void testGetAllCommunitiesWithSelectedType() {
        // Step 1: Create test data (Community__c records)
        List<Community__c> communities = new List<Community__c>();

        communities.add(new Community__c(Name = 'Community 1', Type__c = 'Type A'));
        communities.add(new Community__c(Name = 'Community 2', Type__c = 'Type B'));
        communities.add(new Community__c(Name = 'Community 3', Type__c = 'Type A'));

        // Insert the communities
        insert communities;

        // Step 2: Call the method with a specific type
        Test.startTest();
        List<Community__c> result = CommunityController.getAllCommunities('Type A');
        Test.stopTest();

        // Step 3: Verify the results
        System.assertEquals(2, result.size(), 'Only the communities with Type A should be returned.');
        for (Community__c community : result) {
            System.assertEquals('Type A', community.Type__c, 'The community type should be Type A.');
        }
    }

    @isTest
    static void testGetAllCommunitiesWithEmptyType() {
        // Step 1: Create test data (Community__c records)
        List<Community__c> communities = new List<Community__c>();

        communities.add(new Community__c(Name = 'Community 1', Type__c = 'Type A'));
        communities.add(new Community__c(Name = 'Community 2', Type__c = 'Type B'));
        communities.add(new Community__c(Name = 'Community 3', Type__c = 'Type A'));

        // Insert the communities
        insert communities;

        // Step 2: Call the method with an empty string as type
        Test.startTest();
        List<Community__c> result = CommunityController.getAllCommunities('');
        Test.stopTest();

        // Step 3: Verify the results
        System.assertEquals(3, result.size(), 'All communities should be returned when type is empty.');
    }
}