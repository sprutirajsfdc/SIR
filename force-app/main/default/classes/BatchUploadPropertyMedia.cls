global class BatchUploadPropertyMedia implements Database.Batchable<SObject>, Database.Stateful, Database.AllowsCallouts {

    // List to store successfully updated Property Media records
    List<Property_Media__c> lstUpdatedMedia = new List<Property_Media__c>();

    // Start method: Define the query to fetch records with Description__c not null and Public_URL__c null
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT Id, Description__c, Listing__c, Property__c, Public_URL__c, Name ' +
                       'FROM Property_Media__c ' +
                       'WHERE Description__c != NULL AND Public_URL__c = NULL';
        return Database.getQueryLocator(query);
    }

    // Execute method: Process each batch of records
    global void execute(Database.BatchableContext BC, List<Property_Media__c> scope) {
        for (Property_Media__c objMedia : scope) {
            try {
                // Step 1: Make HTTP GET request to fetch the image
                HttpRequest req = new HttpRequest();
                req.setMethod('GET');
                req.setEndpoint(objMedia.Description__c);
                Http http = new Http();
                HttpResponse res = http.send(req);

                // Step 2: Extract file extension from Description__c URL
                String decodedUrl = EncodingUtil.urlDecode(objMedia.Description__c, 'UTF-8');
                Integer lastDotIndex = decodedUrl.lastIndexOf('.');
                String fileExtension = '';
                if (lastDotIndex != -1) {
                    fileExtension = decodedUrl.substring(lastDotIndex); // E.g., ".jpg"
                }

                // Step 3: If response is successful (status 200), proceed to upload
                if (res.getStatusCode() == 200) {
                    Blob imageBlob = res.getBodyAsBlob();
                    String base64EncodedString = EncodingUtil.base64Encode(imageBlob);

                    // Step 4: Upload to S3 (custom logic in S3ImageUploader)
                    String sPublicURL = S3ImageUploader.filePUT(
                        objMedia.Listing__c, 
                        objMedia.Name + fileExtension, 
                        base64EncodedString
                    );

                    // Step 5: If S3 upload is successful, prepare record for update
                    if (String.isNotBlank(sPublicURL)) {
                        Property_Media__c objUpdateMedia = new Property_Media__c(
                            Id = objMedia.Id,
                            Public_URL__c = sPublicURL
                        );
                        lstUpdatedMedia.add(objUpdateMedia);
                    }
                } else {
                    // Log failure in case the image fetch fails
                    System.debug('Failed to fetch image: ' + objMedia.Description__c);
                    System.debug('Status Code: ' + res.getStatusCode());
                    System.debug('Error Body: ' + res.getBody());
                }

            } catch (Exception e) {
                // Catch any unexpected errors during execution
                System.debug('Exception processing media ID ' + objMedia.Id + ': ' + e.getMessage());
            }
        }

        // Update records after processing the current scope
        if (!lstUpdatedMedia.isEmpty()) {
            update lstUpdatedMedia;
            lstUpdatedMedia.clear();
        }
    }

    // Finish method: Runs after all batches are processed
    global void finish(Database.BatchableContext BC) {
        
    }
}