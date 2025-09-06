public with sharing class FloorPlanController {
   @AuraEnabled(cacheable=true)
    public static String getFloorPlanImage() {
        try {
            // Query the Property_Media__c record with the "Floor Plan" tag
            Property_Media__c media = [
                SELECT Id, ContentDocumentId__c 
                FROM Property_Media__c 
                WHERE Tag__c = 'Floor Plan'
                ORDER BY LastModifiedDate DESC
                LIMIT 1
            ];

            // Get the ContentDocument by Id
            ContentDocument doc = [
                SELECT Id, LatestPublishedVersionId 
                FROM ContentDocument 
                WHERE Id = :media.ContentDocumentId__c
                LIMIT 1
            ];

            // Return the file download URL
            return '/sfc/servlet.shepherd/version/download/' + doc.LatestPublishedVersionId;
        } catch (Exception e) {
            System.debug('Error fetching Floor Plan Image: ' + e.getMessage());
            return null;
        }
    }
}