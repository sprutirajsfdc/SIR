@isTest
public class AgentJourneyControllerTest {

    @testSetup
    static void setupTestData() {
        // Create Profiles
        Profile salesAgentProfile = [SELECT Id FROM Profile WHERE Name = 'Sales Agent' LIMIT 1];
        Profile callCenterProfile = [SELECT Id FROM Profile WHERE Name = 'Call center' LIMIT 1];
        Profile sysAdminProfile = [SELECT Id FROM Profile WHERE Name = 'System Administrator' LIMIT 1];
        
        // Create a test User (Agent)
        User testAgent = new User(
            Alias='asijo',
            Email = 'testagent@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Agent',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = salesAgentProfile.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'testagent' + DateTime.now().getTime() + '@example.com',
            Title = 'Sales Agent'
        );
        insert testAgent;
        
        // Create some Inquiry__c records owned by the testAgent
        List<Inquiry__c> inquiries = new List<Inquiry__c>();
        for (Integer i = 0; i < 3; i++) {
            inquiries.add(new Inquiry__c(
                OwnerId = testAgent.Id,
                Status__c = 'Open',
                Lead_Source__c = 'Web'
             
            ));
        }
        insert inquiries;
        
        // Create Tasks related to inquiries (using WhatId)
        List<Task> tasks = new List<Task>();
        for (Inquiry__c inq : inquiries) {
            tasks.add(new Task(
                Subject = 'Follow up ' + inq.Name,
                ActivityDate = System.today(),
                WhatId = inq.Id,
                Type = 'Call'
            ));
        }
        insert tasks;
    }
    
    @isTest
    static void testGetAgentJourneyData() {
        // Get test user
        User testAgent = [SELECT Id FROM User WHERE Alias = 'asijo' LIMIT 1];
        
        Test.startTest();
        AgentJourneyController.AgentJourneyWrapper wrapper = AgentJourneyController.getAgentJourneyData(testAgent.Id);
        Test.stopTest();
        
        System.assertNotEquals(null, wrapper);
        System.assertEquals(testAgent.Id, wrapper.agent.Id);
        System.assert(wrapper.inquiries.size() > 0, 'Inquiries should be returned');
        System.assert(wrapper.tasks.size() > 0, 'Tasks should be returned');
        
        // Check that tasks are related to inquiries
        Set<Id> inquiryIds = new Set<Id>();
        for (Inquiry__c inq : wrapper.inquiries) {
            inquiryIds.add(inq.Id);
        }
        for (Task t : wrapper.tasks) {
            System.assert(inquiryIds.contains(t.WhatId), 'Task WhatId should be in inquiry IDs');
        }
    }
    
    @isTest
    static void testGetAgents() {
        Test.startTest();
        List<User> agents = AgentJourneyController.getAgents();
        Test.stopTest();
        
        System.assert(agents.size() > 0, 'Should return active agents with correct profiles');
        for (User u : agents) {
            System.assert(u.IsActive, 'User should be active');
            System.assert(
                u.Profile.Name == 'Sales Agent' || 
                u.Profile.Name == 'Call center' || 
                u.Profile.Name == 'System Administrator',
                'User profile should be one of the allowed profiles'
            );
        }
    }
}