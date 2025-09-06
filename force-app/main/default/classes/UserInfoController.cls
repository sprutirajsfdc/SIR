/**
* @File Name : UserInfoController.cls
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

public class UserInfoController {
	 @AuraEnabled(cacheable=true)
    public static User getCurrentUserDetails() {
        // Get the current user
        User currentUser = [SELECT Id,Username,Email,Department,FullPhotoUrl,Title,Name, LastLoginDate  FROM User WHERE Id = :UserInfo.getUserId() LIMIT 1];
        return currentUser;
    }
}