public class CommunityController {
	 @AuraEnabled(cacheable=true)
    public static List<Community__c> getAllCommunities(String selectedType) {
        if (selectedType == null || selectedType == '') {
            return [SELECT Id, Name, Type__c FROM Community__c]; // Return all communities if no type selected
        } else {
            return [SELECT Id, Name, Type__c FROM Community__c WHERE Type__c = :selectedType]; // Filter by type
        }
    }
}