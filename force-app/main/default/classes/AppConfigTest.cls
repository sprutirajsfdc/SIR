@isTest
private class AppConfigTest {
    @isTest
    static void testGetAllKeys() {
        // Create org-default setting record
        AppConfigs__c config = new AppConfigs__c(
            Base_API_URL__c = 'https://test-url.com',
            Access_Token__c = 'test-token',
            Call_History_Id__c = '123'
        );
        insert config;

        // Validate values are pulled correctly
        System.assertEquals('https://test-url.com', AppConfig.get('BaseApiUrl', 'fallback-url'));
        System.assertEquals('test-token', AppConfig.get('AccessToken', 'fallback-token'));
        System.assertEquals('123', AppConfig.get('CallHistoryId', 'fallback-id'));

        // Validate fallback for an unknown key
        System.assertEquals('fallback-value', AppConfig.get('InvalidKey', 'fallback-value'));
    }
}