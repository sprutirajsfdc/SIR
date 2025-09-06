@isTest
public class PhoneNumberValidationMock implements HttpCalloutMock {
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
    
public class PhoneNumberValidationFailureMock implements HttpCalloutMock {
    public HttpResponse respond(HttpRequest req) {
        HttpResponse res = new HttpResponse();
        res.setStatusCode(400);
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"message": "Bad request"}');
        return res;
    }
}

}