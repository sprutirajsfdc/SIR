public class InstallmentReceiptController {
    public Installment__c installment { get; set; }
    public List<Transaction__c> transactions { get; set; }

    public InstallmentReceiptController() {
        Id installmentId = ApexPages.currentPage().getParameters().get('id');

        if (String.isNotBlank(installmentId)) {
            List<Installment__c> instList = [
                SELECT Id, Name, Received_Amout__c, Payable_Installment_Amount__c, Pending_Amount__c, Payment_Structure__c,
                       Installment_Number__c,Installment_Amount__c,Payment_Structure__r.Unit__r.Project__r.Name,
                       Payment_Structure__r.Inquiry__r.Contact__r.Name,
                       Payment_Structure__r.Inquiry__r.Contact__r.Email,
                       Payment_Structure__r.Inquiry__r.Contact__r.MobilePhone 
                FROM Installment__c 
                WHERE Id = :installmentId 
                LIMIT 1
            ];

            if (!instList.isEmpty()) {
                installment = instList[0];

                transactions = [
                    SELECT Id, Name, Transaction_Date__c, Transaction_Amount__c, Transaction_Method__c,Issue_Date__c,Cheque_Number__c 
                    FROM Transaction__c 
                    WHERE Installment__c = :installment.Id
                    ORDER BY Transaction_Date__c ASC
                ];
            } else {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Installment record not found.'));
            }
        } else {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Missing Installment ID.'));
        }
    }
}