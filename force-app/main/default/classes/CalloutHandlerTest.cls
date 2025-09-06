@isTest
private class CalloutHandlerTest {

    @isTest
    static void testHandleInboundCall() {
        // Setup fake response
        Test.setMock(HttpCalloutMock.class, new MockCallout());

        // Create a task with "Inbound" in the subject
        Task t = new Task(
            Subject = 'Inbound Call',
            Status = 'Completed',
            Priority = 'Normal'
        );
        insert t;

        // Call the future method
        Test.startTest();
        CalloutHandler.handleInboundCall(t.Id);
        Test.stopTest();

        // Verify task was updated
        Task updatedTask = [SELECT From_Name__c, From_Number__c, To_Number__c, To_Name__c, Queue_Name__c FROM Task WHERE Id = :t.Id];
        System.assertEquals('John Doe', updatedTask.From_Name__c);
        System.assertEquals('1234567890', updatedTask.From_Number__c);
        System.assertEquals('9876543210', updatedTask.To_Number__c);
        System.assertEquals('Agent Smith', updatedTask.To_Name__c);
        System.assertEquals('Support Queue', updatedTask.Queue_Name__c);
    }

    // Mock class for HTTP responses
    private class MockCallout implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setStatusCode(200);

            if (req.getEndpoint().contains('/callHistory/')) {
                res.setBody(JSON.serialize(new Map<String, Object>{
                    'calleridname' => 'John Doe',
                    'calleridnumber' => '1234567890',
                    'didcalled' => '9876543210',
                    'agentId' => 10,
                    'queueId' => 20
                }));
            } else if (req.getEndpoint().contains('/agent/agents')) {
                res.setBody(JSON.serialize(new List<Map<String, Object>>{
                    new Map<String, Object>{'id' => 10, 'name' => 'Agent Smith'}
                }));
            } else if (req.getEndpoint().contains('/queues/')) {
                res.setBody(JSON.serialize(new List<Map<String, Object>>{
                    new Map<String, Object>{'id' => 20, 'name' => 'Support Queue'}
                }));
            }
            return res;
        }
    }
}