public class ksa_Webhookcontroller {
    @future (callout=true)
    public static void sendToClay(String leadId) {
        // Query the lead data
        Contact leadData = [SELECT Id, LastName, FirstName, Email,Phone FROM Contact WHERE Id = :leadId LIMIT 1];

        // Prepare the HTTP request to send to Clay
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://api.clay.com/v3/sources/webhook/pull-in-data-from-a-webhook-4ca8f803-2b97-4344-b7e2-69252af11e5e'); // Replace with your actual Clay URL
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('x-clay-webhook-auth','822a3ab27644067ae5d7');
        

        // Create a JSON body
        //String name=leadData.LastName+leadData.FirstName
        Map<String, Object> payload = new Map<String, Object>();
        payload.put('leadId', leadData.Id);
        payload.put('LastName', leadData.LastName);
        payload.put('FirstName', leadData.FirstName);
        payload.put('Email', leadData.Email);
        payload.put('Phone', leadData.Phone);

        // Convert the Map to JSON string
        String jsonPayload = JSON.serialize(payload);
        System.debug('jsonPayload:-'+jsonPayload);
        req.setBody(jsonPayload);

        // Send the HTTP request
        Http http = new Http();
        HttpResponse res = http.send(req);

        // Handle the response (optional)
        if (res.getStatusCode() == 200) {
            System.debug('Webhook successful: ' + res.getBody());
        } else {
            System.debug('Webhook failed: ' + res.getStatusCode() + ' ' + res.getBody());
        }
    }
}