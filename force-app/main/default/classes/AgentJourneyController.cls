public with sharing class AgentJourneyController {
    
    @AuraEnabled(cacheable=true)
    public static AgentJourneyWrapper getAgentJourneyData(Id agentId) {
        
        // Query Agent details
        User agent = [
            SELECT Id, Name, SmallPhotoUrl, LastLoginDate,Email,Title,Profile.Name
            FROM User WHERE Id = :agentId LIMIT 1
        ];
        
        // Query Inquiries for the agent
        List<Inquiry__c> inquiries = [
           SELECT Id, Name, Status__c, Contact__r.Name, Lead_Source__c, OwnerId, Owner.Name,CreatedDate,LastModifiedDate,
  (SELECT Id, Closing_Price_SAR__c, ClosingDate__c,Accounted_Date__c, Project__r.Name, Winning_Inquiry__c,Winning_Inquiry__r.Name FROM RelationshipName__r )
FROM Inquiry__c
            WHERE OwnerId = :agentId
        ];
        
        // Collect Inquiry Ids to query Tasks
        Set<Id> inquiryIds = new Set<Id>();
        for (Inquiry__c inq : inquiries) {
            inquiryIds.add(inq.Id);
        }
        
        // Query Tasks related to those inquiries (WhatId lookup)
        List<Task> tasks = new List<Task>();
        if (!inquiryIds.isEmpty()) {
            tasks = [
                SELECT Id, Subject, ActivityDate, Type, WhatId
                FROM Task
                WHERE WhatId IN :inquiryIds
                ORDER BY ActivityDate
            ];
        }
        
        return new AgentJourneyWrapper(agent, inquiries, tasks);
    }
    
    public class AgentJourneyWrapper {
        @AuraEnabled public User agent {get;set;}
        @AuraEnabled public List<Inquiry__c> inquiries {get;set;}
        @AuraEnabled public List<Task> tasks {get;set;}
        
        public AgentJourneyWrapper(User a, List<Inquiry__c> inqs, List<Task> t) {
            agent = a;
            inquiries = inqs;
            tasks = t;
        }
    }
     @AuraEnabled(cacheable=true)
    public static List<User> getAgents() {
        return [SELECT Id, Name, SmallPhotoUrl,IsActive, LastLoginDate,Email,Title,Profile.Name FROM User WHERE IsActive = true AND Profile.Name IN('Sales Agent','Call center','System Administrator')];
    }
}