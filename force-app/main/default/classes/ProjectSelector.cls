// ProjectSelector.cls
public with sharing class ProjectSelector {
    @AuraEnabled(cacheable=true)
    public static List<Project__c> getActiveProjects() {
        return [
            SELECT Id, Name 
            FROM Project__c 
            ORDER BY Name
      
        ];
    }
}