public with sharing class ClientProfileController {
  @AuraEnabled(cacheable=true)
  public static Call_Detail__c getCallDetails(Id callId) {
    return [
      SELECT Id, Call_Date__c, Duration__c, Call_Platform__c, Transcript_Summary__c,
             Sentiment_Anger__c, Sentiment_Frustation__c, Sentiment_Happiness__c, 
             Sentiment_Neutrality__c, Sentiment_Sadness__c,Direction__c,
             Contact__r.Name, Contact__r.Email, Contact__r.Profile_Picture__c, Contact__r.Mobile_Number__c,
             Agent__r.Name, Agent__r.SmallBannerPhotoUrl , Agent__r.Email
      FROM Call_Detail__c
      WHERE Id = :callId
    ];
  }
}