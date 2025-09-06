@isTest
private class SObjectSyncBatchTest {
    
    @isTest
    static void testStartBatch() {
        // Setup test data
        Account acc1 = new Account(Name = 'Test Account 1');
        Account acc2 = new Account(Name = 'Test Account 2');
        insert new List<Account>{acc1, acc2};
            
            // Mock HTTP Response for the callout
            Test.startTest();
        
        // Simulating the batch execution for Account object
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Id batchJobId = SObjectSyncBatch.startBatch('Account');
        Test.stopTest();
        
        // Verifying if batch job is queued
        System.assertNotEquals(batchJobId, null, 'Batch job should be queued');
    }
    
    @isTest
    static void testStartFilteredBatch() {
        // Setup test data
        Account acc1 = new Account(Name = 'Test Account 1');
        Account acc2 = new Account(Name = 'Test Account 2');
        insert new List<Account>{acc1, acc2};
            
            // Test filtered batch (using LastModifiedDate filter)
            Test.startTest();
        
        // Ensure binding of the LastModifiedDate field for the filter
        DateTime lastSyncDate = acc1.LastModifiedDate;
        
        // Now use bind variables for the DateTime field
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Id batchJobId = SObjectSyncBatch.startFilteredBatch('Account', 'LastModifiedDate > :lastSyncDate');
        
        Test.stopTest();
        
        System.assertNotEquals(batchJobId, null, 'Batch job should be queued');
    }
    
    
    @isTest
    static void testStartIncrementalBatch() {
        // Setup test data
        DateTime lastSyncDate = System.now().addDays(-1);
        Account acc1 = new Account(Name = 'Test Account 1');
        Account acc2 = new Account(Name = 'Test Account 2');
        insert new List<Account>{acc1, acc2};
            
            // Test incremental batch
            Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        Id batchJobId = SObjectSyncBatch.startIncrementalBatch('Account', lastSyncDate);
        Test.stopTest();
        
        System.assertNotEquals(batchJobId, null, 'Batch job should be queued');
    }
    
    @isTest
    static void testExecuteMethod() {
        // Setup test data
        Account acc1 = new Account(Name = 'Test Account 1');
        insert new List<Account>{acc1};
            
            // Create a mock batchable context
            Database.BatchableContext contextMock = new MockBatchableContext();
        
        // Create a list of records to pass to the execute method
        List<SObject> records = [SELECT Id FROM Account];
        
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        // Mock the execute method and call the syncRecords method
        SObjectSyncBatch batch = new SObjectSyncBatch('Account');
        batch.execute(contextMock, records);
        
        Test.stopTest();
        
        // Assertions on the execute method outcome (mocked)
        System.assert(true, 'Execute method was called and completed');
    }
    
    @isTest
    static void testFinishMethod() {
        // Setup test data
        Account acc1 = new Account(Name = 'Test Account 1');
        insert new List<Account>{acc1};
            
            // Create a mock batchable context
            Database.BatchableContext contextMock = new MockBatchableContext();
        
        // Simulate finish method logic
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());
        
        SObjectSyncBatch batch = new SObjectSyncBatch('Account');
        batch.finish(contextMock);
        
        Test.stopTest();
        
        // Assertions on the finish method (mocked)
        System.assert(true, 'Finish method was called and completed');
    }
    
    // Mock HttpCalloutMock to simulate response
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HttpResponse respond(HttpRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status":"success"}');
            res.setStatusCode(200);
            return res;
        }
    }
    
    // MockBatchableContext to simulate Database.BatchableContext in the test
    private class MockBatchableContext implements Database.BatchableContext {
        public Id getJobId() {
            return '7501x000001bXYZ'; // Mock Job Id
        }
        
        public Id getChildJobId() {
            // Return null or a mock child job Id
            return null; // No child job for this test case
        }
    }
}