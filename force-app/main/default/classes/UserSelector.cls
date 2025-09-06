public with sharing class UserSelector {
    @AuraEnabled(cacheable=true)
    public static List<User> getActiveUsers() {
        return [SELECT Id, Name,IsActive FROM User WHERE IsActive = true];
    }
}