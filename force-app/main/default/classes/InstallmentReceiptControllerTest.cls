@isTest
public class InstallmentReceiptControllerTest {

    @isTest
    static void testInstallmentReceiptController() {
        // Mock callout
        //Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        // Create Agency Client Contact
        Contact agencyClient = new Contact(
            LastName = 'Test Client',
            Email = 'client@test.com',
            Phone = '1234567890'
        );
        insert agencyClient;

       

        // Create Payment Structure
        Payment_Structure__c paymentStructure = new Payment_Structure__c(
            Paid_Amount_Percent__c = 10
        );
        insert paymentStructure;

        // Create Installment
        Installment__c installment = new Installment__c(
            Name = 'Test Installment',
            Installment_Amount__c = 1500,
            Payment_Structure__c = paymentStructure.Id
        );
        insert installment;

        // Create Transactions
        Transaction__c tx1 = new Transaction__c(
            Transaction_Amount__c = 500,
            Transaction_Date__c = Date.today().addDays(-2),
            Transaction_Method__c = 'Cheque',
            Cheque_Number__c = 'CHQ12345',
            Installment__c = installment.Id
        );
        insert tx1;

        Transaction__c tx2 = new Transaction__c(
            Transaction_Amount__c = 500,
            Transaction_Date__c = Date.today().addDays(-1),
            Transaction_Method__c = 'Bank Transfer',
            Installment__c = installment.Id
        );
        insert tx2;

        // Create dummy VF page to avoid "Page does not exist" error
        PageReference pageRef = new PageReference('/apex/DummyVFPage');
        Test.setCurrentPage(pageRef);

        // Set the page parameter for Installment ID
        ApexPages.currentPage().getParameters().put('id', installment.Id);

        // Execute Controller
        InstallmentReceiptController controller = new InstallmentReceiptController();

      
    }
}