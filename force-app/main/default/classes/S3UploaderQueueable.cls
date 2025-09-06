public class S3UploaderQueueable implements Queueable, Database.AllowsCallouts {
    
    private String recordId;
    private String fileName;
    private blob fileBlob;
    
    public S3UploaderQueueable(String recordId, String fileName, Blob fileBlob) {
        this.recordId = recordId;
        this.fileName = fileName;
        this.fileBlob = fileBlob;
    }
    
    public void execute(QueueableContext context) {
        try {
            // Upload to AWS S3
            String publicImageURL = S3ImageUploader.filePUT(recordId, fileName, fileBlob);
            System.debug(' Public image URL: ' + publicImageURL);
            
            // Fetch or create Property__c
            Listing__c listing = [SELECT Property__c, Name, Auto_Generated_broker_reference_ID__c FROM Listing__c WHERE Id = :recordId LIMIT 1];
            
            Id propertyId;
            if (listing.Property__c == null) {
                Property__c newProperty = new Property__c();
                newProperty.Name = 'P-' + listing.Auto_Generated_broker_reference_ID__c;
                insert newProperty;
                
                propertyId = newProperty.Id;
                listing.Property__c = propertyId;
                update listing;
            } else {
                propertyId = listing.Property__c;
            }
            //Now that propertyId is guaranteed, fetch max sort order
            Integer maxSortOrder = 0;
            AggregateResult[] results = [
                SELECT MAX(Sort_On_Website__c) maxSort
                FROM Property_Media__c
                WHERE Property__c = :propertyId
            ];
            if (!results.isEmpty() && results[0].get('maxSort') != null) {
                maxSortOrder = Integer.valueOf(String.valueOf(results[0].get('maxSort')));
            }
            System.debug('Current max Sort_On_Website__c: ' + maxSortOrder);
            
            // Insert Property_Media__c record
            Property_Media__c media = new Property_Media__c();
            media.Property__c = propertyId;
            media.Listing__c = recordId;
            media.Name = fileName;
            media.Sort_On_Website__c = maxSortOrder + 1; 
            media.Public_URL__c = publicImageURL;
            insert media;
            
        } catch (Exception e) {
            System.debug('Upload Error: ' + e.getMessage() + ' Stack: ' + e.getStackTraceString());
            throw new AuraHandledException('Failed to upload file: ' + e.getMessage());
        }
    }
}