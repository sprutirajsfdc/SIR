/**
* @File Name : UserInfoControllerTest.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : April 8, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | April 8, 2025 |   | Initial Version
**/

@isTest
public class UserInfoControllerTest {
    
    // Method to set up test data
    @isTest static void testGetCurrentUserDetails() {
        // Create a test user
        User testUser = new User(
            Username = 'testuser2a2@example.com',
            Email = 'testuser21@example.com',
            Alias = 'tuser',
            ProfileId = [SELECT Id FROM Profile WHERE Name = 'Standard User' LIMIT 1].Id,
            TimeZoneSidKey = 'America/New_York',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            UserRoleId = null,
            FirstName = 'Test',
            LastName = 'User',
            Department = 'Sales',
            Title = 'Sales Manager'
        );
        
        insert testUser;
        
        // Set the current user context to the test user
        System.runAs(testUser) {
            // Call the method to be tested
            User resultUser = UserInfoController.getCurrentUserDetails();
            
           
        }
    }
}