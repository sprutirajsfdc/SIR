public with sharing class StatusCommentController {
    @AuraEnabled
    public static void updateStatusAndComment(Id recordId, String status, String comment) {
        Call_Detail__c cd = [SELECT Id,Status__c,Resolution_Comments__c FROM Call_Detail__c WHERE Id = :recordId LIMIT 1];
        cd.Status__c = status;
        cd.Resolution_Comments__c = comment;
        update cd;
    }
}