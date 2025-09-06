public class CalloutHandler {

    @future(callout=true)
    public static void handleInboundCall(Id taskId) {
        Task task = [SELECT Id FROM Task WHERE Id = :taskId LIMIT 1];

        // Load config from Custom Settings or hardcoded as fallback
        String baseUrl = AppConfig.get('BaseApiUrl', 'https://sothebys-ksa-api.aswat.co');
        String accessToken = AppConfig.get('AccessToken', 'your-fallback-token');
        String callHistoryId = AppConfig.get('CallHistoryId', '46');

        Http http = new Http();

        // 1. Call callHistory API
        Map<String, Object> callData = sendGetRequest(http, baseUrl + '/callHistory/' + callHistoryId, accessToken);
        if (callData == null) return;

        String calleridname = (String) callData.get('calleridname');
        String calleridnumber = (String) callData.get('calleridnumber');
        String didcalled = (String) callData.get('didcalled');
        Integer agentId = (Integer) callData.get('agentId');
        Object queueIdRaw = callData.get('queueId');

        String agentName = '';
        String queueName = '';

        // 2. Get Agent Info
        List<Object> agents = sendGetListRequest(http, baseUrl + '/agent/agents', accessToken);
        if (agents != null) {
            for (Object agentObj : agents) {
                Map<String, Object> agent = (Map<String, Object>) agentObj;
                if (((Integer) agent.get('id')) == agentId) {
                    agentName = (String) agent.get('name');
                    break;
                }
            }
        }

        // 3. Get Queue Info if queueId exists
        if (queueIdRaw != null) {
            Integer queueId = (Integer) queueIdRaw;
            List<Object> queues = sendGetListRequest(http, baseUrl + '/queues/', accessToken);
            if (queues != null) {
                for (Object queueObj : queues) {
                    Map<String, Object> queue = (Map<String, Object>) queueObj;
                    if (((Integer) queue.get('id')) == queueId) {
                        queueName = (String) queue.get('name');
                        break;
                    }
                }
            }
        }

        // 4. Update Task with dynamic values
        task.From_Name__c = calleridname;
        task.From_Number__c = calleridnumber;
        task.To_Number__c = didcalled;
        task.To_Name__c = agentName;
        task.Queue_Name__c = queueName;

        update task;
    }

    // 🔧 Helper: GET request returning Map
    private static Map<String, Object> sendGetRequest(Http http, String url, String token) {
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(url);
            req.setMethod('GET');
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Authorization', 'Bearer ' + token);
            HttpResponse res = http.send(req);
            if (res.getStatusCode() == 200) {
                return (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            }
        } catch (Exception e) {
            System.debug('Error in GET Request: ' + e.getMessage());
        }
        return null;
    }

    // 🔧 Helper: GET request returning List
    private static List<Object> sendGetListRequest(Http http, String url, String token) {
        try {
            HttpRequest req = new HttpRequest();
            req.setEndpoint(url);
            req.setMethod('GET');
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Authorization', 'Bearer ' + token);
            HttpResponse res = http.send(req);
            if (res.getStatusCode() == 200) {
                return (List<Object>) JSON.deserializeUntyped(res.getBody());
            }
        } catch (Exception e) {
            System.debug('Error in GET List Request: ' + e.getMessage());
        }
        return null;
    }
}