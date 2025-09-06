public class SObjectSyncCallout {
    
    public static final String NAMED_CREDENTIAL = 'MasterOrgNameCreds';
    private static final Integer BATCH_SIZE = 200;
    public static final String ENDPOINT_PATH = '/services/apexrest/SObjectSync/v1/'; // Endpoint should now be generic

    // Generic Sync Method
    public static SyncResult syncRecords(List<SObject> records) {
        SyncResult result = new SyncResult();

        if (records == null || records.isEmpty()) {
            result.success = false;
            result.message = 'No records provided for sync';
            return result;
        }
        
        String defaultRegionValue = null;
        Schema.DescribeFieldResult fieldDescribe = Contact.Region__c.getDescribe();
        List<Schema.PicklistEntry> picklistEntries = fieldDescribe.getPicklistValues();
        for (Schema.PicklistEntry entry : picklistEntries) {
            if (entry.isDefaultValue()) {
                defaultRegionValue = entry.getValue();
                break;
            }
        }
        system.debug('default Region Value--'+defaultRegionValue);
        
        try {
            String objectName = String.valueOf(records[0].getSObjectType());

            List<Map<String, Object>> dataList = prepareGenericData(records);

            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:' + NAMED_CREDENTIAL + ENDPOINT_PATH);
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setTimeout(120000);

            GenericSyncRequest payload = new GenericSyncRequest();
            payload.sObjectType = objectName;
            payload.records = dataList;
            payload.sourceOrgId = UserInfo.getOrganizationId();
            payload.sourceOrgRegion = defaultRegionValue;
            payload.requestTime = System.now();
            payload.externalIdField = 'External_Source_ID__c';

            req.setBody(JSON.serialize(payload));

            Http http = new Http();
            HttpResponse res = http.send(req);

            result = processResponse(res);

        } catch (Exception e) {
            result.success = false;
            result.message = 'Sync failed: ' + e.getMessage();
        }

        return result;
    }

    public static List<Map<String, Object>> prepareGenericData(List<SObject> records) {
        List<Map<String, Object>> dataList = new List<Map<String, Object>>();
        Schema.SObjectType objType = records[0].getSObjectType();
        Map<String, Schema.SObjectField> fieldsMap = objType.getDescribe().fields.getMap();
		Integer i=0;
        for (SObject rec : records) {
            i++;
            system.debug('*****************'+i);
            Map<String, Object> row = new Map<String, Object>();
            Object recordId = rec.get('Id');
            for (String fieldName : fieldsMap.keySet()) {
                Schema.DescribeFieldResult fDesc = fieldsMap.get(fieldName).getDescribe();
                if (fDesc.isUpdateable() && rec.get(fieldName) != null) {
                    //system.debug(fieldName+'--'+rec.get(fieldName));
                    row.put(fieldName, rec.get(fieldName));
                }
            }
            
            row.put('External_Source_ID__c', recordId);
            dataList.add(row);
        }

        return dataList;
    }

    public static SyncResult processResponse(HttpResponse response) {
        SyncResult result = new SyncResult();
        if (response.getStatusCode() == 200 || response.getStatusCode() == 201) {
            try {
                result = (SyncResult) JSON.deserialize(response.getBody(), SyncResult.class);
                system.debug('result--'+result);
            } catch (Exception e) {
                result.success = false;
                result.message = 'Failed to parse response: ' + e.getMessage();
            }
        } else {
            result.success = false;
            result.message = 'HTTP Error ' + response.getStatusCode() + ': ' + response.getStatus();
        }
        //system.debug('result--'+result);
        return result;
    }

    // Payload wrapper classes
    public class GenericSyncRequest {
        public String sObjectType;
        public List<Map<String, Object>> records;
        public String sourceOrgId;
        public String sourceOrgRegion;
        public DateTime requestTime;
        public String externalIdField;
    }

    public class SyncResult {
        public Boolean success = false;
        public String message;
        public Integer processedCount = 0;
        public Integer errorCount = 0;
        public List<String> errors = new List<String>();
    }

    public class CalloutException extends Exception {}
}