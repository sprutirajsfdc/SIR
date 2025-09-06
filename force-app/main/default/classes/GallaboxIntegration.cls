public class GallaboxIntegration {

    @InvocableMethod(label='Send WhatsApp Message' description='Send WhatsApp messages through Gallabox for a single Inquiry ID')
    public static void sendMessage(List<String> inquiryIds) {
        if (inquiryIds == null || inquiryIds.isEmpty()) {
            System.debug('No Inquiry IDs provided to send messages.');
            return;
        }

        String inquiryId = inquiryIds[0];
        System.enqueueJob(new SendMessageQueueable(inquiryId));
    }

    public static void sendWhatsAppMessage(String inquiryId, String ownerName, String ownerPhone, Id ownerId) {
        try {
            	Inquiry__c inquiry = [
                SELECT Id, Sharing_Rule__c, Name
                FROM Inquiry__c
                WHERE Id = :inquiryId
                LIMIT 1
            ];

            String sharingRule = inquiry.Sharing_Rule__c;
            String channelId = '';
            String templateName = '';
            String InquiryName = inquiry.Name;

            if (sharingRule == 'Red Sea Sotheby\'s International Realty') {
                channelId = '67b8207b232578bef4c62454';
                templateName = 'salesforce_newlead_agent_notification_utility_rsg_';
            } else if (sharingRule == 'Saudi Arabia Sotheby\'s International Realty') {
                channelId = '6732e72daa59f7467e0ab99e';
                templateName = 'salesforce_newlead_agent_notification_utility_ksa';
            } else {
                System.debug('No matching sharing rule found. Skipping WhatsApp notification.');
                return;
            }

            System.debug('Sharing Rule Name:' + sharingRule);

            Gallabox__mdt headerMetadata = [
                SELECT apiKey__c, Api_Secret__c, Content_Type__c, Endpoint__c
                FROM Gallabox__mdt
                WHERE MasterLabel = 'GallaboxIntegration'
                LIMIT 1
            ];

            String endpoint = headerMetadata.Endpoint__c;
            String apiKey = headerMetadata.apiKey__c;
            String apiSecret = headerMetadata.Api_Secret__c;
            String contentType = headerMetadata.Content_Type__c;

            String inquiryLink = inquiryId + '/view';

            Map<String, Object> messageBody = new Map<String, Object>{
                'channelId' => channelId,
                'channelType' => 'whatsapp',
                'recipient' => new Map<String, String>{
                    'name' => ownerName,
                    'phone' => ownerPhone
                },
                'whatsapp' => new Map<String, Object>{
                    'type' => 'template',
                    'template' => new Map<String, Object>{
                        'templateName' => templateName,
                        'bodyValues' => new Map<String, String>{
                            'Agent_Name' => ownerName,
                            'Inquiry_Name' => InquiryName,
                            'Link' => inquiryLink
                        },
                        'buttonValues' => new List<Map<String, Object>>{
                            new Map<String, Object>{
                                'index' => 0,
                                'sub_type' => 'url',
                                'parameters' => new Map<String, String>{
                                    'type' => 'text',
                                    'text' => inquiryLink
                                }
                            }
                        }
                    }
                }
            };

            String payload = JSON.serialize(messageBody);

            Http http = new Http();
            HttpRequest httpRequest = new HttpRequest();
            httpRequest.setEndpoint(endpoint);
            httpRequest.setMethod('POST');
            httpRequest.setHeader('apiKey', apiKey);
            httpRequest.setHeader('apiSecret', apiSecret);
            httpRequest.setHeader('Content-Type', contentType);
            httpRequest.setBody(payload);

            HttpResponse response = http.send(httpRequest);

            processWhatsAppResponse(response, inquiryId, ownerId);

        } catch (Exception e) {
            System.debug('Error while sending WhatsApp message for Inquiry ID ' + inquiryId + ': ' + e.getMessage());
            logWhatsAppError(inquiryId, ownerId, e.getMessage());
        }
    }

    private static void processWhatsAppResponse(HttpResponse response, String inquiryId, Id ownerId) {
        try {
            if (response.getStatusCode() == 202) {
                System.debug('Message sent successfully: ' + response.getBody());
                Map<String, Object> responseBody = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());

                Whatsapp__c whatsappRecord = new Whatsapp__c();
                whatsappRecord.Name = (String) responseBody.get('id');
                whatsappRecord.Message_Log__c = (String) responseBody.get('message');
                whatsappRecord.Message_Status__c = (String) responseBody.get('status');
                whatsappRecord.Inquiry__c = inquiryId;
                whatsappRecord.Agent__c = ownerId;
                insert whatsappRecord;
            } else {
                System.debug('Failed to send message. Status: ' + response.getStatusCode() + ', Response: ' + response.getBody());
                logWhatsAppError(inquiryId, ownerId, response.getBody());
            }
        } catch (Exception e) {
            System.debug('Error processing WhatsApp response: ' + e.getMessage());
        }
    }

    private static void logWhatsAppError(String inquiryId, Id ownerId, String errorMessage) {
        Whatsapp__c whatsappRecord = new Whatsapp__c();
        whatsappRecord.Name = 'Error';
        whatsappRecord.Message_Log__c = errorMessage;
        whatsappRecord.Inquiry__c = inquiryId;
        whatsappRecord.Agent__c =ownerId;
        insert whatsappRecord;
    }

    public class SendMessageQueueable implements Queueable, Database.AllowsCallouts {
        private String inquiryId;

        public SendMessageQueueable(String inquiryId) {
            this.inquiryId = inquiryId;
        }

        public void execute(QueueableContext context) {
            try {
                	Inquiry__c requestRecord = [
                    SELECT Id, Owner.Name, OwnerId
                    FROM Inquiry__c
                    WHERE Id = :inquiryId
                    LIMIT 1
                ];


                User ownerRecord = [
                    SELECT Id, Whatsapp_Number__c
                    FROM User
                    WHERE Id = :requestRecord.OwnerId
                    LIMIT 1
                ];

                String ownerName = requestRecord.Owner.Name;
                String ownerPhone = ownerRecord.Whatsapp_Number__c;

                if (String.isEmpty(ownerPhone)) {
                    System.debug('No phone number found for owner of Inquiry ID: ' + inquiryId);
                    return;
                }

                GallaboxIntegration.sendWhatsAppMessage(inquiryId, ownerName, ownerPhone, requestRecord.OwnerId);

            } catch (Exception e) {
                System.debug('Error while preparing to send message for Inquiry ID ' + inquiryId + ': ' + e.getMessage());
            }
        }
    }
}