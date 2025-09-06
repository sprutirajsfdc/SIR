/**
* @File Name : PDFShiftService.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : August 17, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 17, 2025 |   | Initial Version
**/

public with sharing class PDFShiftService {

    @AuraEnabled
    public static String generatePdf(String htmlContent, String fileName){
        try {
            if (String.isBlank(htmlContent)) {
                return 'Error: HTML content is empty.';
            }

            String apiKey = 'sk_f5b7505ea55f7cdb5f107261d019c8f8e9873e42'; // Use env variable in prod
            String endpoint = 'https://api.pdfshift.io/v3/convert/pdf';

            HttpRequest req = new HttpRequest();
            req.setEndpoint(endpoint);
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('X-API-Key', apiKey);

            // Ensure filename ends with .pdf
            if (String.isBlank(fileName)) {
                fileName = 'document.pdf';
            } else if (!fileName.toLowerCase().endsWith('.pdf')) {
                fileName += '.pdf';
            }

            // Clean filename - only allow alphanumeric, dash, underscore, and dot
            String safeFileName = fileName.replaceAll('[^A-Za-z0-9._-]', '_');

            // Build payload with exact html content and filename
            Map<String, Object> payload = new Map<String, Object>{
                'source' => htmlContent,
                'filename' => safeFileName,
                'use_print' => true,
                'landscape' => false,
                'sandbox' => false
            };

            req.setBody(JSON.serialize(payload));

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                if (responseMap.containsKey('url')) {
                    return 'Success: ' + (String) responseMap.get('url');
                } else {
                    return 'Error: PDF generated but no URL returned.';
                }
            } else {
                return 'Error: ' + res.getStatusCode() + ' - ' + res.getBody();
            }

        } catch (Exception ex) {
            return 'Exception: ' + ex.getMessage();
        }
    }
}