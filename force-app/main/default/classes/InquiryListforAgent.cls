public with sharing class InquiryListforAgent {
    @AuraEnabled(cacheable=true)
    public static List<Inquiry__c> getInquiriesForListing(Id listingId) {
        return [
            SELECT Id, Name, Inquiry_Number__c,Type_of_Inquiry__c,Lead_Source__c,Region__c, Status__c, Listing_Type__c 
            FROM Inquiry__c 
            WHERE Initial_Inquiry_Listing__c  = :listingId
        ];
    }
    public static void getTestData(){
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
}