public class sObjectSyncInvocable {
    @InvocableMethod(label='Launch Batch Job' description='Starts batch job with parameters')
    public static void launchBatch(List<BatchParameters> params) {
        if (!params.isEmpty()) {
            BatchParameters param = params[0];
            SObjectSyncBatch batch = new SObjectSyncBatch(param.inputValue);
            Database.executeBatch(batch, param.batchSize);
        }
    }
    
    public class BatchParameters {
        @InvocableVariable(label='Input Value' required=true)
        public String inputValue;
        
        @InvocableVariable(label='Batch Size' required=false)
        public Integer batchSize = 200;
    }
}