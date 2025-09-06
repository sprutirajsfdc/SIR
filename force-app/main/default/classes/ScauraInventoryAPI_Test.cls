@IsTest
private class ScauraInventoryAPI_Test {

    @TestSetup
    static void setupData() {
        // Create a Project__c record
        Project__c proj = new Project__c(
            Name = 'Test Project',
            Offboarded__c = false,
            CurrencyIsoCode = 'SAR'
            // Add other fields from Scaura_Fields fieldset if required
        );
        insert proj;

        // Create a Unit__c record linked to the Project
        Unit__c unit = new Unit__c(
            Name = 'Test Unit',
            Project__c = proj.Id,
            Offboarded__c = false
            // Add other fields from Scaura_Fields fieldset if required
        );
        insert unit;
    }

    @IsTest
    static void testDoGet() {
        // Mock request/response context
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();

        req.requestUri = '/services/apexrest/scaurasync/v/projects';
        req.httpMethod = 'GET';

        RestContext.request = req;
        RestContext.response = res;

        Test.startTest();
        ScauraInventoryAPI.doGet();
        Test.stopTest();

        // Assertions
        System.assertEquals(
            200,
            RestContext.response.statusCode,
            'Status code should be 200'
        );

        System.assert(
            RestContext.response.responseBody != null,
            'Response body should not be null'
        );

        String xml = RestContext.response.responseBody.toString();

        System.assert(
            xml.contains('<Projects>'),
            'Response should contain <Projects>'
        );
        System.assert(
            xml.contains('<Project>'),
            'Response should contain <Project>'
        );
        System.assert(
            xml.contains('<Units>'),
            'Response should contain <Units>'
        );
        System.assert(
            xml.contains('<Unit>'),
            'Response should contain <Unit>'
        );
    }
}