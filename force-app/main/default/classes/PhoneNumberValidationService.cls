public with sharing class PhoneNumberValidationService {
    @AuraEnabled(cacheable=false)
    public static String validatePhoneNumber(String phoneNumber, Id contactId) {
        String apiKey = 'eKAHlHj6jsSVjuYoAjIkmjk1IZpEEBPT';
        String url = 'https://api.apilayer.com/number_verification/validate?number=' + EncodingUtil.urlEncode(phoneNumber, 'UTF-8');

        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint(url);
        request.setMethod('GET');
        request.setHeader('apikey', apiKey);

        HttpResponse response = http.send(request);

        if (response.getStatusCode() == 200) {
            String responseBody = response.getBody();

            // Deserialize JSON response
            Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(responseBody);

            // Create and populate Validation__c record
            Validation__c validation = new Validation__c();
            validation.Contact__c = contactId;
            validation.Carrier__c = (String) parsed.get('carrier');
            validation.Country_Code__c = (String) parsed.get('country_code');
            validation.Country_Name__c = (String) parsed.get('country_name');
            validation.Country_Prefix__c = (String) parsed.get('country_prefix');
            validation.International_Format__c = (String) parsed.get('international_format');
            validation.Line_Type__c = (String) parsed.get('line_type');
            validation.Local_Format__c = (String) parsed.get('local_format');
            validation.Location__c = (String) parsed.get('location');
            //validation.Mobile_Number__c = (String) parsed.get('number');
            validation.Validation_Status__c = ((Boolean) parsed.get('valid')) ? 'Valid' : 'Invalid';

            insert validation;

            return responseBody;
        } else {
            throw new AuraHandledException('API call failed: ' + response.getBody());
        }
    }
}