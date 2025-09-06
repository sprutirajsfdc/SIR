public with sharing class ClayIntegrationController {
    
    // Standard send method
    @AuraEnabled
    public static void sendContactToClay(String contactId) {
        sendToClayAsync(contactId);
    }

    // RSG-specific send method
    @AuraEnabled
    public static void sendRsgContactToClay(String contactId) {
        // Optionally, validate Sharing Rule before async callout
        Contact c = [SELECT Id, Sharing_Rule__c FROM Contact WHERE Id = :contactId LIMIT 1];
        if (c.Sharing_Rule__c == 'Red Seas Global') {
            sendToClayRsgAsync(contactId);
        } else {
            throw new AuraHandledException('This contact is not under Red Seas Global sharing rule.');
        }
    }

    // Standard async callout
    @future (callout=true)
    public static void sendToClayAsync(String contactId) {
        try {
            Contact contact = [SELECT Id, FirstName, LastName, Email, Phone, Enriched_Information__c FROM Contact WHERE Id = :contactId LIMIT 1];

            HttpRequest req = new HttpRequest();
            req.setEndpoint('https://api.clay.com/v3/sources/webhook/pull-in-data-from-a-webhook-4ca8f803-2b97-4344-b7e2-69252af11e5e');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('x-clay-webhook-auth', 'ed86fc38de214dd0ac7f'); // Optional

            Map<String, Object> payload = new Map<String, Object>();
            payload.put('ContactId', contact.Id);
            payload.put('FirstName', contact.FirstName);
            payload.put('LastName', contact.LastName);
            payload.put('Email', contact.Email);
            payload.put('Phone', contact.Phone);

            req.setBody(JSON.serialize(payload));

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                System.debug('Clay callout successful: ' + res.getBody());
                contact.Enriched_Information__c = true;
                update contact;
            } else {
                System.debug('Clay callout failed: ' + res.getStatus() + ' - ' + res.getBody());
            }

        } catch (Exception e) {
            System.debug('Error in sendToClayAsync: ' + e.getMessage());
        }
    }

    // RSG-specific async logic (currently same as general; customize if needed)
    @future (callout=true)
    public static void sendToClayRsgAsync(String contactId) {
        try {
            Contact contact = [SELECT Id, FirstName, LastName, Email, Phone, Enriched_Information__c FROM Contact WHERE Id = :contactId LIMIT 1];

            HttpRequest req = new HttpRequest();
            req.setEndpoint('https://api.clay.com/v3/sources/webhook/pull-in-data-from-a-webhook-4ca8f803-2b97-4344-b7e2-69252af11e5e');
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('x-clay-webhook-auth', 'ed86fc38de214dd0ac7f');

            Map<String, Object> payload = new Map<String, Object>();
            payload.put('ContactId', contact.Id);
            payload.put('FirstName', contact.FirstName);
            payload.put('LastName', contact.LastName);
            payload.put('Email', contact.Email);
            payload.put('Phone', contact.Phone);

            req.setBody(JSON.serialize(payload));

            Http http = new Http();
            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                System.debug('RSG Clay callout successful: ' + res.getBody());
                contact.Enriched_Information__c = true;
                update contact;
            } else {
                System.debug('RSG Clay callout failed: ' + res.getStatus() + ' - ' + res.getBody());
            }

        } catch (Exception e) {
            System.debug('Error in sendToClayRsgAsync: ' + e.getMessage());
        }
    }
}