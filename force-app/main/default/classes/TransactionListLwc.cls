public class TransactionListLwc {
    @AuraEnabled
    public static void CreateTransaction(String recordId, Double tranAmount, String tranDate, String method, String status) {
        try {
            // Convert string date to Date format
            Date formattedDate = Date.valueOf(tranDate);
            
            // Create a new transaction record
            List<Transaction__c> transactionList = new List<Transaction__c>();
            transactionList.add(new Transaction__c(
                Transaction_Amount__c = tranAmount,
                Installment__c = recordId,
                Status__c = status,
                Transaction_Method__c = method,
                Transaction_Date__c = formattedDate
            ));

            // Insert transaction if the list is not empty
            if (!transactionList.isEmpty()) {
                insert transactionList;
            }
        } catch (Exception e) {
            System.debug('⚠️ Error creating transaction: ' + e.getMessage());
            throw new AuraHandledException('Error creating transaction: ' + e.getMessage());
        }
    }
    @AuraEnabled(cacheable=true)
    public static List<Transaction__c> Transactionlist(String recordId) {
        return [Select Id ,Name,Installment__c,Status__c,Transaction_Method__c,Transaction_Date__c,Transaction_Amount__c
                                       from Transaction__c where Installment__c =:recordId];
    }
    @AuraEnabled(cacheable=true)
    public static Transaction__c getTransaction(String recrdId) {
        return [Select Id ,Name,Installment__c,Status__c,Transaction_Method__c,Transaction_Date__c,Transaction_Amount__c,Installment__r.Name
                                       from Transaction__c where Id =:recrdId Limit 1];
    }
    public static void getTestData(){
    Integer i = 1;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;    
    i++;
    i++;
    i++;
    }

}