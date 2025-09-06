@isTest
public class AgentLoginStreakControllerTest {
    
    @testSetup
    static void setupTestData() {
        Profile salesAgentProfile = [SELECT Id FROM Profile WHERE Name = 'Sales Agent' LIMIT 1];

        // Create sample agent users
        List<User> agents = new List<User>();
        for (Integer i = 0; i < 3; i++) {
            agents.add(new User(
                FirstName = 'Agent',
                LastName = 'Test' + i,
                Alias = 'atest' + i,
                Email = 'agent' + i + '@test.com',
                Username = 'agent' + i + '@test.com.' + System.currentTimeMillis(),
                TimeZoneSidKey = 'Asia/Kolkata',
                LocaleSidKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US',
                ProfileId = salesAgentProfile.Id
            ));
        }
        insert agents;
    }

    @isTest
    static void testGetAgentsLoginStreak() {
        Test.startTest();
        List<AgentLoginStreakController.AgentLoginStreakWrapper> streaks = AgentLoginStreakController.getAgentsLoginStreak();
        Test.stopTest();

        for (AgentLoginStreakController.AgentLoginStreakWrapper streak : streaks) {
            System.assertNotEquals(null, streak.agentId);
            System.assertNotEquals(null, streak.agentName);
            System.assertNotEquals(null, streak.loginStreak);
        }
    }
}