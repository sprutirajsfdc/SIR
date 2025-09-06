public with sharing class PortalSyndicationController {

    @AuraEnabled
    public static void generateLinks(Id listingId) {
        if (listingId == null) {
            throw new AuraHandledException('Listing Id is required');
        }

        // ✅ Fetch Listing Data
        Listing__c listing = [
            SELECT Id, 	Address__c, Area_Town__c,	City__c 
            FROM Listing__c 
            WHERE Id = :listingId
            LIMIT 1
        ];

        // ✅ Generate JSON for selected fields
        String fieldsJson = JSON.serialize(new Map<String, Object>{
            'Address' => listing.Address__c,
            'Age'     => listing.Area_Town__c,
            'Area'    => listing.City__c
        });

        // ✅ Create public link for fields JSON (Example URL)
        String fieldsLink = createPublicLink(fieldsJson);

        // ✅ Fetch related media files
        List<ContentDocumentLink> fileLinks = [
            SELECT ContentDocument.LatestPublishedVersionId, ContentDocument.Title
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :listingId
        ];

        List<Map<String, String>> filesData = new List<Map<String, String>>();
        for (ContentDocumentLink cdl : fileLinks) {
            filesData.add(new Map<String, String>{
                'Title' => cdl.ContentDocument.Title,
                'URL'   => '/sfc/servlet.shepherd/version/download/' + cdl.ContentDocument.LatestPublishedVersionId
            });
        }

        // ✅ Generate JSON for files
        String filesJson = JSON.serialize(filesData);

        // ✅ Create public link for files JSON (Example URL)
        String filesLink = createPublicLink(filesJson);

        // ✅ Store links in Listing__c object
        listing.Website_Title__c = fieldsLink;
        listing.Website_Title__c = filesLink;

        update listing;
    }

    // ✅ Helper method to create public link (Example for AWS or other public storage)
    public static String createPublicLink(String jsonData) {
        // ⚠️ Is example ke liye JSON ko Base64 me convert kar rahe hain (actual link creation ke liye AWS ya external service use karni padegi)
        String encodedData = EncodingUtil.base64Encode(Blob.valueOf(jsonData));
        return 'https://example.com/public/json/' + encodedData;
    }
}