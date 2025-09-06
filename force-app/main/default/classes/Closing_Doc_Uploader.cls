/**
* @File Name : Closing_Doc_Uploader.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : May 15, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | May 15, 2025 |   | Initial Version
**/

public with sharing class Closing_Doc_Uploader {
    @AuraEnabled
    public static void uploadFile(String fileName, String base64Data, String recordId) {
        try {
            
            System.debug('Starting file upload process');
            System.debug('RecordId: ' + recordId);

            if (String.isBlank(base64Data)) {
                throw new AuraHandledException('File data is empty.');
            }
            if (String.isBlank(fileName)) {
                throw new AuraHandledException('File name is empty.');
            }
            String publicImgaeURL=S3ImageClosingUploder.filePUT(recordId,fileName,base64Data);
            System.debug('Public image:'+publicImgaeURL );
           
            // ✅ Get next Doc_Sequence_number__c (safe aggregate query)
            AggregateResult ar = [SELECT MAX(Doc_Sequence_number__c) maxSeq FROM Closing_Document__c WHERE Closing__c = :recordId];
            Decimal maxSortOrder = (Decimal) ar.get('maxSeq');
            Integer nextSortOrder = (maxSortOrder != null) ? Integer.valueOf(maxSortOrder.intValue()) + 1 : 1;

            // ✅ Create Property_Media__c record
            Closing_Document__c media = new Closing_Document__c();
            media.Closing__c = recordId;
            media.Doc_Sequence_number__c = nextSortOrder;
            media.Format_type__c = 'Jepg';
            media.Type_of_Document__c='Doc';                                              
            media.Public_URL__c = publicImgaeURL;
            insert media;
            
        } catch (Exception e) {
            System.debug('Upload Error: ' + e.getMessage());
            throw new AuraHandledException('Failed to upload file: ' + e.getMessage());
        }
    }

    @AuraEnabled
    public static List<Closing_Document__c> getUploadedImages(String recordId) {
        if (String.isBlank(recordId)) {
            throw new AuraHandledException('Record ID is required.');
        }
        // ✅ Fetch Property_Media__c records directly
        return [SELECT Id, Doc_Sequence_number__c, Public_URL__c FROM Closing_Document__c WHERE Closing__c = :recordId ORDER BY Doc_Sequence_number__c ASC];
    }

    @AuraEnabled
    public static void updateImageOrder(List<Map<String, Object>> mediaList) {
        if (mediaList != null && !mediaList.isEmpty()) {
            List<Closing_Document__c> mediaRecords = new List<Closing_Document__c>();
            for (Map<String, Object> item : mediaList) {
                Closing_Document__c media = new Closing_Document__c();
                media.Id = (String) item.get('id');
                media.Doc_Sequence_number__c = ((Decimal) item.get('serialNumber')).intValue();
                mediaRecords.add(media);
            }

            // ✅ Use Database.update for better performance
            if (!mediaRecords.isEmpty()) {
                Database.update(mediaRecords, false);
            }
        }
    }
}