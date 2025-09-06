/**
* @File Name : UserSelectorTest.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : August 6, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 6, 2025 |   | Initial Version
**/

@isTest
public class UserSelectorTest {
    @isTest
    static void testGetActiveUsers() {
        // Create test users
        Profile p = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1];
        
        User activeUser1 = new User(
            Alias = 'actusr1',
            Email = 'activeusersfdc1@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'ActiveOne',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'activeusersfdc1@test.com',
            IsActive = true
        );

        User activeUser2 = new User(
            Alias = 'actusr2',
            Email = 'activeusefozir2@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'ActiveTwo',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'activeusefozir2@test.com',
            IsActive = true
        );

        User inactiveUser = new User(
            Alias = 'inactusr',
            Email = 'inactiveuskinger@test.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'Inactive',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            UserName = 'inactiveuskinger@test.com',
            IsActive = false
        );

        insert new List<User> { activeUser1, activeUser2, inactiveUser };

        // Test method
        Test.startTest();
        List<User> activeUsers = UserSelector.getActiveUsers();
        Test.stopTest();

        // Assertions
        System.assertNotEquals(null, activeUsers, 'Returned list should not be null');
        // Ensure only active users are returned
        for(User u : activeUsers) {
            System.assert(u.IsActive, 'All users returned should be active');
        }
        // Check that at least the two active users we created are in the result
        Set<Id> activeUserIds = new Set<Id>{ activeUser1.Id, activeUser2.Id };
        Boolean foundActiveUsers = false;
        for(User u : activeUsers) {
            if(activeUserIds.contains(u.Id)) {
                foundActiveUsers = true;
                break;
            }
        }
        System.assert(foundActiveUsers, 'Active users created in test should be returned');
    }
}