@isTest
private class AgentScoreBatchTest {
    @TestSetup
    static void setupTestData() {
        // Create test users (agents)
        Profile p = [SELECT Id FROM Profile WHERE Name='Standard User'];
        List<User> agents = new List<User>();
        for (Integer i = 0; i < 3; i++) {
            agents.add(new User(
                Alias = 'sf0' + i,
                Email = 'sfdc890' + i + '@spcreation.com',
                EmailEncodingKey = 'UTF-8',
                LastName = 'sfdc890' + i,
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                ProfileId = p.Id,
                TimeZoneSidKey = 'America/Los_Angeles',
                UserName = 'sfdc890' + i + '@spcreation.com'
            ));
        }
        insert agents;
        
        // Create test inquiries
        List<Inquiry__c> inquiries = new List<Inquiry__c>();
        for (User agent : agents) {
            for (Integer i = 0; i < 5; i++) {
                inquiries.add(new Inquiry__c(
                    OwnerId = agent.Id,
                    Status__c = (i < 2) ? 'Won' : 'Open',
                    Flaged__c = (i == 0)
                ));
            }
        }
        insert inquiries;
        
        // Create test tasks for some inquiries
        List<Task> tasks = new List<Task>();
        for (Inquiry__c inq : inquiries) {
            // Add a quick response task
            tasks.add(new Task(
                WhatId = inq.Id,
                Description = 'Called client to discuss requirements and budget'
            ));
            
            // Add some follow-up tasks
            if (inq.Status__c == 'Won') {
                tasks.add(new Task(
                    WhatId = inq.Id,
                    Description = 'Followed up with client about requirements'
                ));
            }
        }
        insert tasks;
    }
    
    @isTest
    static void testBatchExecution() {
        // Create mock for LoginHistory queries
        Test.startTest();
        
      
        
        // Test the schedulable interface
        AgentScoreBatch scheduler = new AgentScoreBatch();
        scheduler.execute(null);
        
        // Test the batch directly
        Database.executeBatch(new AgentScoreBatch(), 200);
        
        Test.stopTest();
        
        // Verify results
        List<Agent_Score__c> scores = [SELECT Id, Agent__c, Total_Score__c, 
                                      Flagged_Inquiry_Count__c, Inquries_Closed_Count__c,
                                      Avg_Response_Time__c, Weekend_Logins__c, Login_Streak__c,
                                      Activity_Score__c, Notes_Quality_Score__c,
                                      Consistency_Score__c, Speed_Score__c
                                      FROM Agent_Score__c];
        
        System.assertNotEquals(0, scores.size(), 'Should have created agent scores');
        
        for (Agent_Score__c score : scores) {
            System.assert(score.Total_Score__c != null, 'Total score should be set');
            System.assert(score.Flagged_Inquiry_Count__c != null, 'Flagged count should be set');
            System.assert(score.Inquries_Closed_Count__c != null, 'Closed count should be set');
            System.assertNotEquals('00:00:00', score.Avg_Response_Time__c, 'Should have response time');
            System.assert(score.Weekend_Logins__c != null, 'Weekend logins should be set');
            System.assert(score.Login_Streak__c != null, 'Login streak should be set');
            System.assert(score.Activity_Score__c != null, 'Activity score should be set');
            System.assert(score.Notes_Quality_Score__c != null, 'Notes quality should be set');
            System.assert(score.Consistency_Score__c != null, 'Consistency score should be set');
            System.assert(score.Speed_Score__c != null, 'Speed score should be set');
        }
    }
    
    @isTest
    static void testFormatTime() {
        System.assertEquals('01:30:45', AgentScoreBatch.formatTime(5445), 'Format 1 hour, 30 minutes, 45 seconds');
        System.assertEquals('00:05:00', AgentScoreBatch.formatTime(300), 'Format 5 minutes');
        System.assertEquals('00:00:10', AgentScoreBatch.formatTime(10), 'Format 10 seconds');
    }
}