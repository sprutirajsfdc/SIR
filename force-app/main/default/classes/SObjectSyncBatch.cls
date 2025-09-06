public class SObjectSyncBatch implements Database.Batchable<SObject>, Database.AllowsCallouts, Database.Stateful {
    
    private String sObjectTypeName;
    private String whereClause;
    private DateTime lastSyncDate;
    private Integer totalProcessed = 0;
    private Integer totalSuccessful = 0;
    private Integer totalFailed = 0;
    private List<String> errorMessages = new List<String>();
    private DateTime startTime;
    
    public SObjectSyncBatch(String sObjectTypeName) {
        this.sObjectTypeName = sObjectTypeName;
    }
    
    public SObjectSyncBatch(String sObjectTypeName, String whereClause) {
        this.sObjectTypeName = sObjectTypeName;
        this.whereClause = whereClause;
    }
    
    public SObjectSyncBatch(String sObjectTypeName, DateTime lastSyncDate) {
        this.sObjectTypeName = sObjectTypeName;
        this.lastSyncDate = lastSyncDate;
        this.whereClause = lastSyncDate != null ? 'LastModifiedDate > :lastSyncDate' : '';
    }
    
    public Database.QueryLocator start(Database.BatchableContext context) {
        startTime = DateTime.now();
        
        if (!Schema.getGlobalDescribe().containsKey(sObjectTypeName)) {
            System.debug('Invalid sObject: ' + sObjectTypeName);
            return null; // If invalid, return null to stop batch execution
        }
        
        Schema.SObjectType sObjType = Schema.getGlobalDescribe().get(sObjectTypeName);
        Map<String, Schema.SObjectField> fieldsMap = sObjType.getDescribe().fields.getMap();
        
        List<String> updateableFields = new List<String>();
        for (Schema.SObjectField field : fieldsMap.values()) {
            if (field.getDescribe().isUpdateable()) {
                //system.debug(field.getDescribe().getName());
                updateableFields.add(field.getDescribe().getName());
            }
        }
        
        String fieldList = String.join(updateableFields, ',');
        String soql = 'SELECT Id,' + fieldList + ' FROM ' + sObjectTypeName;
        
        if (String.isNotBlank(whereClause)) {
            soql += ' WHERE ' + whereClause;
        }
        
        soql += ' ORDER BY LastModifiedDate DESC';
        
        System.debug('Dynamic Batch SOQL: ' + soql);
        return Database.getQueryLocator(soql);
    }
    
    public void execute(Database.BatchableContext context, List<SObject> records) {
        System.debug('Processing batch of ' + records.size() + ' ' + sObjectTypeName + ' records');
        
        try {
            SObjectSyncCallout.SyncResult result = SObjectSyncCallout.syncRecords(records);
            errorMessages = result.errors;
            logSyncResult(result, records.size(), context.getJobId());
            createBatchLog(result, records.size(), context.getJobId());
            
        } catch (Exception e) {
            logBatchError(e, records.size(), context.getJobId());
        }
    }
    
    public void finish(Database.BatchableContext context) {
        try {
            AsyncApexJob job = [
                SELECT Id, Status, NumberOfErrors, JobItemsProcessed, 
                TotalJobItems, CompletedDate, ExtendedStatus
                FROM AsyncApexJob 
                WHERE Id = :context.getJobId()
            ];
            
            createJobSummary(job);
            
        } catch (Exception e) {
            System.debug('Error in finish: ' + e.getMessage());
        }
    }
    
    private void logSyncResult(SObjectSyncCallout.SyncResult result, Integer batchSize, Id jobId) {
        
        String logMessage = 'Batch Job: ' + jobId + 
            ' - Success: ' + result.success + 
            ', Processed: ' + result.processedCount + 
            ', Errors: ' + result.errorCount + 
            ', Batch Size: ' + batchSize;
        
        totalProcessed += batchSize;
        totalSuccessful += result.processedCount;
        totalFailed += result.errorCount;
        //errorMessages.add(result.errors);    
        System.debug(logMessage);
        
        if (result.errors != null && !result.errors.isEmpty()) {
            for (String error : result.errors) {
                System.debug('Batch Error: ' + error);
            }
        }
    }
    
    private void logBatchError(Exception e, Integer batchSize, Id jobId) {
        String errorMessage = 'Batch Job: ' + jobId + 
            ' - Batch execution failed for ' + batchSize + 
            ' contacts. Error: ' + e.getMessage();
        
        System.debug(errorMessage);
    }
    
    private void createBatchLog(SObjectSyncCallout.SyncResult result, Integer batchSize, Id jobId) {
        try {
            // Example custom object structure:
            /*
Contact_Sync_Log__c logRecord = new Contact_Sync_Log__c(
Batch_Job_Id__c = String.valueOf(jobId),
Batch_Size__c = batchSize,
Success__c = result.success,
Processed_Count__c = result.processedCount,
Error_Count__c = result.errorCount,
Error_Messages__c = result.errors != null ? String.join(result.errors, '\n') : null,
Sync_Message__c = result.message,
Sync_Timestamp__c = System.now()
);

insert logRecord;
*/
            System.debug('createBatchLog method');
            
        } catch (Exception e) {
            System.debug('Error creating batch log: ' + e.getMessage());
        }
    }
    
    private void createJobSummary(AsyncApexJob job) {
        try {
            // Example job summary custom object:
            // Create wrapper object with all processing statistics
            BatchProcessingResult resultSummary = new BatchProcessingResult();
            resultSummary.totalRecordsProcessed = totalProcessed;
            resultSummary.totalRecordsSuccessful = totalSuccessful;
            resultSummary.totalRecordsFailed = totalFailed;
            resultSummary.errorMessages = errorMessages;
            resultSummary.startTime = startTime;
            resultSummary.endTime = DateTime.now();
            resultSummary.batchJobId = String.valueOf(job.Id);
            resultSummary.sourceOrgId = UserInfo.getOrganizationId();
            resultSummary.sourceOrgRegion = 'KSA';
            resultSummary.sObjectType = sObjectTypeName;
            
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            
            // Use Named Credential for authentication
            String endpoint = 'callout:' + SObjectSyncCallout.NAMED_CREDENTIAL + '/services/apexrest/sObjectJobSummary/v1/';
            request.setEndpoint(endpoint);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setTimeout(120000); // 2 minutes timeout
            
            
            String requestBody = JSON.serialize(resultSummary);
            request.setBody(requestBody);
            
            System.debug('Making callout to: ' + endpoint);
            System.debug('Request body size: ' + requestBody.length());
            
            HttpResponse response = http.send(request);
            
            System.debug('Response Status for Crete Job Summary: ' + response.getStatus());
            System.debug('Response Status Code for Crete Job Summary: ' + response.getStatusCode());
            System.debug('Response Body for Crete Job Summary: ' + response.getBody());
            /*
Contact_Sync_Job_Summary__c summary = new Contact_Sync_Job_Summary__c(
Job_Id__c = String.valueOf(job.Id),
Status__c = job.Status,
Total_Items__c = job.TotalJobItems,
Processed_Items__c = job.JobItemsProcessed,
Error_Count__c = job.NumberOfErrors,
Completed_Date__c = job.CompletedDate,
Extended_Status__c = job.ExtendedStatus
);

insert summary;
*/
            System.debug('Job summary would be created here if custom object exists');
        } catch (Exception e) {
            System.debug('Error sending job summary: ' + e.getMessage());
        }
    }
    
    // Static entry methods
    public static Id startBatch(String objectName) {
        return Database.executeBatch(new sObjectSyncBatch(objectName), 200);
    }
    
    public static Id startFilteredBatch(String objectName, String whereClause) {
        return Database.executeBatch(new sObjectSyncBatch(objectName, whereClause), 200);
    }
    
    public static Id startIncrementalBatch(String objectName, DateTime lastSyncDate) {
        return Database.executeBatch(new sObjectSyncBatch(objectName, lastSyncDate), 200);
    }
    
    // Wrapper class to hold batch processing results
    public class BatchProcessingResult {
        public Integer totalRecordsProcessed { get; set; }
        public Integer totalRecordsSuccessful { get; set; }
        public Integer totalRecordsFailed { get; set; }
        public List<String> errorMessages { get; set; }
        public DateTime startTime { get; set; }
        public DateTime endTime { get; set; }
        public String batchJobId { get; set; }
        public String sourceOrgId { get; set; }
        public String sourceOrgRegion { get; set; }
        public String sObjectType { get; set; }
        
        public BatchProcessingResult() {
            this.errorMessages = new List<String>();
        }
    }
}