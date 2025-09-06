/**
* @File Name : ClayIntegrationController_Test.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : June 25, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | June 25, 2025 |   | Initial Version
**/
@isTest
public class ClayIntegrationController_Test {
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
        ClayIntegrationController.sendContactToClay(testContact.Id);
        Test.stopTest();
        
        
        System.assertEquals(1, [SELECT Count() FROM Contact WHERE Id = :testContact.Id]);
    }
    @isTest
    public static void testsendToClayRsgAsync() {
        Contact testContact = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'john.doe@example.com',
            Phone = '123-456-7890'
        );
        insert testContact;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        Test.startTest();
        ClayIntegrationController.sendToClayRsgAsync(testContact.Id);
        Test.stopTest();
        
        
        System.assertEquals(1, [SELECT Count() FROM Contact WHERE Id = :testContact.Id]);
    }
}