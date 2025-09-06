public class RSG_Webhookcontroller {
    @future (callout=true)
    public static void sendToClay(String leadId) {
        // Query the lead data including owner name
        Contact leadData = [SELECT Id, LastName, FirstName, Email,Phone,Sharing_Rule__c FROM Contact WHERE Id = :leadId LIMIT 1];

        // Prepare the HTTP request to send to Clay
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://api.clay.com/v3/sources/webhook/pull-in-data-from-a-webhook-6cac7092-6056-4b4e-8103-51dc6dcaa71a');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('x-clay-webhook-auth', '3f66b585e77c86686ce5');

        // Create a JSON body
        Map<String, Object> payload = new Map<String, Object>();
        payload.put('leadId', leadData.Id);
        payload.put('LastName', leadData.LastName);
        payload.put('FirstName', leadData.FirstName);
        payload.put('Email', leadData.Email);
        payload.put('Phone', leadData.Phone);

        // Convert the Map to JSON string
        String jsonPayload = JSON.serialize(payload);
        System.debug('jsonPayload: ' + jsonPayload);
        req.setBody(jsonPayload);

        // Send the HTTP request
        Http http = new Http();
        HttpResponse res = http.send(req);

        // Handle the response
        if (res.getStatusCode() == 200) {
            System.debug('Webhook successful: ' + res.getBody());
        } else {
            System.debug('Webhook failed: ' + res.getStatusCode() + ' ' + res.getBody());
        }
    }
}