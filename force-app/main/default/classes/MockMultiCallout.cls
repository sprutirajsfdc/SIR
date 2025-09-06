public class MockMultiCallout implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        if (req.getEndpoint().contains('publish')) {
            res.setBody('{"success": true}');
        } else if (req.getEndpoint().contains('fetch')) {
            res.setBody('{"listingData": "example"}');
        }
        res.setStatusCode(200);
        return res;
    }
}