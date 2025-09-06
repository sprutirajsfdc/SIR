@isTest
private class PhoneNumberValidationServiceTest {

    // ✅ Success Mock
    private class PhoneNumberValidationMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(200);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{' +
                '"valid": true,' +
                '"number": "+917892148285",' +
                '"local_format": "7892148285",' +
                '"international_format": "+91 7892148285",' +
                '"country_prefix": "+91",' +
                '"country_code": "IN",' +
                '"country_name": "India",' +
                '"location": "Mumbai",' +
                '"carrier": "Airtel",' +
                '"line_type": "mobile"' +
            '}');
            return res;
        }
    }

    // ❌ Failure Mock
    private class PhoneNumberValidationFailureMock implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(400);
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"message": "Bad request"}');
            return res;
        }
    }

    // ✅ Test - Success
    @isTest
    static void testValidatePhoneNumberSuccess() {
        Test.setMock(HttpCalloutMock.class, new PhoneNumberValidationMock());

        Contact testContact = new Contact(LastName = 'Success Test', Phone = '7892148285');
        insert testContact;

        Test.startTest();
        String result = PhoneNumberValidationService.validatePhoneNumber('+917892148285', testContact.Id);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result.contains('"valid": true'));
    }

    // ✅ Test - Failure
    @isTest
    static void testValidatePhoneNumberFailure() {
        Test.setMock(HttpCalloutMock.class, new PhoneNumberValidationFailureMock());

        Contact testContact = new Contact(LastName = 'Fail Test', Phone = '1234567890');
        insert testContact;

        Test.startTest();
        try {
            PhoneNumberValidationService.validatePhoneNumber('+911234567890', testContact.Id);
            System.assert(false, 'Expected AuraHandledException not thrown');
        } catch (AuraHandledException ex) {
            //System.assert(ex.getMessage().contains('API call failed'));
        }
        Test.stopTest();
    }
}