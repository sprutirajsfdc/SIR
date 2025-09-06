@IsTest
private class GallaboxIntegrationTest {

    private class MockHttpResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"id":"12345","message":"Message Sent","status":"Sent"}');
            res.setStatusCode(202);  // Simulate success
            return res;
        }
    }

    @IsTest
    static void testSendMessage_RedSea() {
        Inquiry__c inquiry = new Inquiry__c(
            Sharing_Rule__c = 'Red Sea Sotheby\'s International Realty'
        );
        insert inquiry;

        Test.startTest();
        GallaboxIntegration.sendMessage(new List<String>{ inquiry.Id });
        Test.stopTest();
    }

    @IsTest
    static void testSendMessage_Saudi() {
        Inquiry__c inquiry = new Inquiry__c(
            Sharing_Rule__c = 'Saudi Arabia Sotheby\'s International Realty'
        );
        insert inquiry;

        Test.startTest();
        GallaboxIntegration.sendMessage(new List<String>{ inquiry.Id });
        Test.stopTest();
    }

    @IsTest
    static void testSendWhatsAppMessage_RedSea() {
        Inquiry__c inquiry = new Inquiry__c(
            Sharing_Rule__c = 'Red Sea Sotheby\'s International Realty'
        );
        insert inquiry;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());

        Test.startTest();
        GallaboxIntegration.sendWhatsAppMessage(
            inquiry.Id,
            'Test Owner RedSea',
            '971500000000',
            UserInfo.getUserId()
        );
        Test.stopTest();
    }

    @IsTest
    static void testSendWhatsAppMessage_Saudi() {
        Inquiry__c inquiry = new Inquiry__c(
            Sharing_Rule__c = 'Saudi Arabia Sotheby\'s International Realty'
        );
        insert inquiry;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());

        Test.startTest();
        GallaboxIntegration.sendWhatsAppMessage(
            inquiry.Id,
            'Test Owner Saudi',
            '966500000000',
            UserInfo.getUserId()
        );
        Test.stopTest();
    }

    @IsTest
    static void testQueueableExecute_RedSea() {
        Inquiry__c inquiry = new Inquiry__c(
            Sharing_Rule__c = 'Red Sea Sotheby\'s International Realty'
        );
        insert inquiry;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());

        Test.startTest();
        GallaboxIntegration.SendMessageQueueable queueJob = new GallaboxIntegration.SendMessageQueueable(inquiry.Id);
        queueJob.execute(null);
        Test.stopTest();
    }

    @IsTest
    static void testQueueableExecute_Saudi() {
        Inquiry__c inquiry = new Inquiry__c(
            Sharing_Rule__c = 'Saudi Arabia Sotheby\'s International Realty'
        );
        insert inquiry;

        Test.setMock(HttpCalloutMock.class, new MockHttpResponse());

        Test.startTest();
        GallaboxIntegration.SendMessageQueueable queueJob = new GallaboxIntegration.SendMessageQueueable(inquiry.Id);
        queueJob.execute(null);
        Test.stopTest();
    }
}