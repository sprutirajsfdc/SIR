@isTest
public class ksa_Webhookcontroller_test {
private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setBody('{"status":"success"}');
            return res;
        }
    }
	@isTest
    public static void testSendToClay() {
        Contact testContact = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'john.doe@example.com',
            Phone = '123-456-7890'
        );
        insert testContact;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        Test.startTest();
        ksa_Webhookcontroller.sendToClay(testContact.Id);
        Test.stopTest();
        
        
        System.assertEquals(1, [SELECT Count() FROM Contact WHERE Id = :testContact.Id]);
    }
}