public class AppConfig {
    // Retrieves a config value from the custom setting 'AppConfigs__c' (Hierarchy)
    public static String get(String key, String fallback) {
        AppConfigs__c setting = AppConfigs__c.getOrgDefaults(); // ✅ FIXED

        if (setting != null) {
            if (key == 'BaseApiUrl' && String.isNotBlank(setting.Base_API_URL__c)) {
                return setting.Base_API_URL__c;
            }
            if (key == 'AccessToken' && String.isNotBlank(setting.Access_Token__c)) {
                return setting.Access_Token__c;
            }
            if (key == 'CallHistoryId' && String.isNotBlank(setting.Call_History_Id__c)) {
                return setting.Call_History_Id__c;
            }
        }
        return fallback;
    }
}