public with sharing class FileDeleteHandler {

    @AuraEnabled
    public static void handleFileDelete(List<Id> contentDocumentIds) {
        if (contentDocumentIds != null && !contentDocumentIds.isEmpty()) {
            try {
                // Step 1: Get related Property_Media__c records
                List<Property_Media__c> mediaRecords = [SELECT Id, Property__c FROM Property_Media__c WHERE ContentDocumentId__c IN :contentDocumentIds];
                
                Set<Id> propertyIds = new Set<Id>();
                
                if (!mediaRecords.isEmpty()) {
                    for (Property_Media__c media : mediaRecords) {
                        propertyIds.add(media.Property__c);
                    }
                    
                    // Step 2: Delete Property_Media__c records
                    delete mediaRecords;
                    
                    // Step 3: Delete Properties if no more media exists
                    List<Property__c> propertiesToDelete = [SELECT Id FROM Property__c WHERE Id IN :propertyIds AND Id NOT IN (SELECT Property__c FROM Property_Media__c  WHERE Property__c IN :propertyIds)];

                    if (!propertiesToDelete.isEmpty()) {
                        delete propertiesToDelete;
                    }

                    // Step 4: Adjust serial numbers for remaining records
                    for (Id propertyId : propertyIds) {
                        List<Property_Media__c> remainingMedia = [SELECT Id, Sort_On_Website__c FROM Property_Media__c WHERE Property__c = :propertyId ORDER BY Sort_On_Website__c ASC];

                        Integer sortOrder = 1;
                        for (Property_Media__c media : remainingMedia) {
                            media.Sort_On_Website__c = sortOrder;
                            sortOrder++;
                        }

                        if (!remainingMedia.isEmpty()) {
                            update remainingMedia;
                        }
                    }
                }
                
                // Step 5: Delete ContentDocument records
                List<ContentDocument> docsToDelete = [SELECT Id FROM ContentDocument WHERE Id IN :contentDocumentIds];
                
                if (!docsToDelete.isEmpty()) {
                    delete docsToDelete;
                }
            } catch (Exception e) {
                System.debug('Error while deleting file: ' + e.getMessage());
                throw new AuraHandledException('Failed to delete file: ' + e.getMessage());
            }
        }
    }
}