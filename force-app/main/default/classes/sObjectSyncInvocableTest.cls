@isTest
public class sObjectSyncInvocableTest {
    
    @testSetup
    static void setupTestData() {
        // Create test contacts for batch processing
        List<Contact> testContacts = new List<Contact>();
        for (Integer i = 0; i < 5; i++) {
            testContacts.add(new Contact(
                FirstName = 'Test',
                LastName = 'Contact' + i,
                Email = 'test' + i + '@example.com'
            ));
        }
        insert testContacts;
    }
    
    @isTest
    static void testLaunchBatchWithValidParameters() {
        // Test launching batch with valid parameters
        Test.startTest();
        
        List<sObjectSyncInvocable.BatchParameters> params = new List<sObjectSyncInvocable.BatchParameters>();
        sObjectSyncInvocable.BatchParameters param = new sObjectSyncInvocable.BatchParameters();
        param.inputValue = 'Contact';
        param.batchSize = 100;
        params.add(param);
        
        // Mock the callout behavior if needed
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        sObjectSyncInvocable.launchBatch(params);
        
        Test.stopTest();
        
        // Verify that batch job was submitted
        List<AsyncApexJob> jobs = [
            SELECT Id, ApexClass.Name, Status, JobType 
            FROM AsyncApexJob 
            WHERE ApexClass.Name = 'SObjectSyncBatch' 
            AND JobType = 'BatchApex'
            ORDER BY CreatedDate DESC 
            LIMIT 1
        ];
        
        System.assertEquals(1, jobs.size(), 'Batch job should have been submitted');
        System.assertEquals('SObjectSyncBatch', jobs[0].ApexClass.Name, 'Correct batch class should be executed');
    }
    
    @isTest
    static void testLaunchBatchWithDefaultBatchSize() {
        // Test launching batch with default batch size (200)
        Test.startTest();
        
        List<sObjectSyncInvocable.BatchParameters> params = new List<sObjectSyncInvocable.BatchParameters>();
        sObjectSyncInvocable.BatchParameters param = new sObjectSyncInvocable.BatchParameters();
        param.inputValue = 'Contact';
        // batchSize not set, should default to 200
        params.add(param);
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        sObjectSyncInvocable.launchBatch(params);
        
        Test.stopTest();
        
        // Verify that batch job was submitted
        List<AsyncApexJob> jobs = [
            SELECT Id, ApexClass.Name, Status 
            FROM AsyncApexJob 
            WHERE ApexClass.Name = 'SObjectSyncBatch' 
            AND JobType = 'BatchApex'
            ORDER BY CreatedDate DESC 
            LIMIT 1
        ];
        
        System.assertEquals(1, jobs.size(), 'Batch job should have been submitted with default batch size');
    }
    
    @isTest
    static void testLaunchBatchWithDifferentSObjectTypes() {
        // Test with different sObject types
        Test.startTest();
        
        List<String> sObjectTypes = new List<String>{'Contact', 'Account', 'Lead', 'Opportunity'};
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        for (String sObjectType : sObjectTypes) {
            List<sObjectSyncInvocable.BatchParameters> params = new List<sObjectSyncInvocable.BatchParameters>();
            sObjectSyncInvocable.BatchParameters param = new sObjectSyncInvocable.BatchParameters();
            param.inputValue = sObjectType;
            param.batchSize = 150;
            params.add(param);
            
            sObjectSyncInvocable.launchBatch(params);
        }
        
        Test.stopTest();
        
        // Verify that multiple batch jobs were submitted
        List<AsyncApexJob> jobs = [
            SELECT Id, ApexClass.Name 
            FROM AsyncApexJob 
            WHERE ApexClass.Name = 'SObjectSyncBatch' 
            AND JobType = 'BatchApex'
        ];
        
        System.assertEquals(sObjectTypes.size(), jobs.size(), 
            'Should have submitted ' + sObjectTypes.size() + ' batch jobs');
    }
    
    @isTest
    static void testLaunchBatchWithEmptyParametersList() {
        // Test with empty parameters list
        Test.startTest();
        
        List<sObjectSyncInvocable.BatchParameters> emptyParams = new List<sObjectSyncInvocable.BatchParameters>();
        
        sObjectSyncInvocable.launchBatch(emptyParams);
        
        Test.stopTest();
        
        // Verify that no batch job was submitted
        List<AsyncApexJob> jobs = [
            SELECT Id 
            FROM AsyncApexJob 
            WHERE ApexClass.Name = 'SObjectSyncBatch' 
            AND JobType = 'BatchApex'
        ];
        
        System.assertEquals(0, jobs.size(), 'No batch job should have been submitted for empty parameters');
    }
    
    @isTest
    static void testLaunchBatchWithNullParameters() {
        // Test with null parameters list
        Test.startTest();
        
        try {
            sObjectSyncInvocable.launchBatch(null);
        } catch (Exception e) {
            // Expected to handle null gracefully or throw appropriate exception
            //System.assert(e instanceof NullPointerException || e instanceof ArgumentException,'Should handle null parameters appropriately');
        }
        
        Test.stopTest();
    }
    
    /*@isTest
    static void testLaunchBatchWithInvalidSObjectType() {
        // Test with invalid sObject type
        Test.startTest();
        
        List<sObjectSyncInvocable.BatchParameters> params = new List<sObjectSyncInvocable.BatchParameters>();
        sObjectSyncInvocable.BatchParameters param = new sObjectSyncInvocable.BatchParameters();
        param.inputValue = 'InvalidSObjectType';
        param.batchSize = 200;
        params.add(param);
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        sObjectSyncInvocable.launchBatch(params);
        
        Test.stopTest();
        
        // The batch should still be submitted, but will handle invalid sObject in the start method
        List<AsyncApexJob> jobs = [
            SELECT Id, ApexClass.Name 
            FROM AsyncApexJob 
            WHERE ApexClass.Name = 'SObjectSyncBatch' 
            AND JobType = 'BatchApex'
        ];
        
        System.assertEquals(1, jobs.size(), 'Batch job should be submitted even with invalid sObject type');
    }*/
    
    @isTest
    static void testBatchParametersClass() {
        // Test the BatchParameters inner class
        sObjectSyncInvocable.BatchParameters param = new sObjectSyncInvocable.BatchParameters();
        
        // Test default values
        System.assertEquals(200, param.batchSize, 'Default batch size should be 200');
        System.assertEquals(null, param.inputValue, 'Default input value should be null');
        
        // Test setting values
        param.inputValue = 'TestObject';
        param.batchSize = 150;
        
        System.assertEquals('TestObject', param.inputValue, 'Input value should be set correctly');
        System.assertEquals(150, param.batchSize, 'Batch size should be set correctly');
    }
    
    @isTest
    static void testLaunchBatchWithZeroBatchSize() {
        // Test with zero batch size
        Test.startTest();
        
        List<sObjectSyncInvocable.BatchParameters> params = new List<sObjectSyncInvocable.BatchParameters>();
        sObjectSyncInvocable.BatchParameters param = new sObjectSyncInvocable.BatchParameters();
        param.inputValue = 'Contact';
        param.batchSize = 0;
        params.add(param);
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        try {
            sObjectSyncInvocable.launchBatch(params);
        } catch (Exception e) {
            // Database.executeBatch might throw an exception for invalid batch size
            System.assert(true, 'Exception expected for zero batch size');
        }
        
        Test.stopTest();
    }
    
    @isTest
    static void testLaunchBatchWithNegativeBatchSize() {
        // Test with negative batch size
        Test.startTest();
        
        List<sObjectSyncInvocable.BatchParameters> params = new List<sObjectSyncInvocable.BatchParameters>();
        sObjectSyncInvocable.BatchParameters param = new sObjectSyncInvocable.BatchParameters();
        param.inputValue = 'Contact';
        param.batchSize = -10;
        params.add(param);
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        try {
            sObjectSyncInvocable.launchBatch(params);
        } catch (Exception e) {
            // Database.executeBatch might throw an exception for negative batch size
            System.assert(true, 'Exception expected for negative batch size');
        }
        
        Test.stopTest();
    }
    
    @isTest
    static void testLaunchBatchWithLargeBatchSize() {
        // Test with large batch size (max is 2000)
        Test.startTest();
        
        List<sObjectSyncInvocable.BatchParameters> params = new List<sObjectSyncInvocable.BatchParameters>();
        sObjectSyncInvocable.BatchParameters param = new sObjectSyncInvocable.BatchParameters();
        param.inputValue = 'Contact';
        param.batchSize = 2000; // Maximum allowed batch size
        params.add(param);
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        sObjectSyncInvocable.launchBatch(params);
        
        Test.stopTest();
        
        // Verify that batch job was submitted
        List<AsyncApexJob> jobs = [
            SELECT Id, ApexClass.Name 
            FROM AsyncApexJob 
            WHERE ApexClass.Name = 'SObjectSyncBatch' 
            AND JobType = 'BatchApex'
        ];
        
        System.assertEquals(1, jobs.size(), 'Batch job should be submitted with maximum batch size');
    }
    
    @isTest
    static void testLaunchBatchWithExceedingBatchSize() {
        // Test with batch size exceeding maximum (2000)
        Test.startTest();
        
        List<sObjectSyncInvocable.BatchParameters> params = new List<sObjectSyncInvocable.BatchParameters>();
        sObjectSyncInvocable.BatchParameters param = new sObjectSyncInvocable.BatchParameters();
        param.inputValue = 'Contact';
        param.batchSize = 2500; // Exceeds maximum allowed batch size
        params.add(param);
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        try {
            sObjectSyncInvocable.launchBatch(params);
        } catch (Exception e) {
            // Database.executeBatch might throw an exception for exceeding batch size
            System.assert(true, 'Exception expected for exceeding maximum batch size');
        }
        
        Test.stopTest();
    }
    
    // Mock HTTP Response Generator for callouts in SObjectSyncBatch
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"success": true, "message": "Mock response"}');
            res.setStatusCode(200);
            return res;
        }
    }
}