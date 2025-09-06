// GroupSelector.cls
public with sharing class GroupSelector {
    @AuraEnabled(cacheable=true)
    public static List<Assignment_Group__c> getAssignmentGroups() {
        return [
            SELECT Id, Name 
            FROM Assignment_Group__c 
            ORDER BY Name
        ];
    }
}