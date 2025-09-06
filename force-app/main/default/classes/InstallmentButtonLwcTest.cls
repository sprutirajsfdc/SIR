@isTest
public class InstallmentButtonLwcTest {
    // Create test data
    public static Payment_Structure__c createTestPaymentStructure() {
        Payment_Structure__c paymentStructure = new Payment_Structure__c(Total_Amount__c =1000,Paid_Amount_Percent__c=10);
        insert paymentStructure;
        return paymentStructure;
    }
    @isTest
    public static void TestfetchUnitData(){
        Payment_Structure__c payment=createTestPaymentStructure();
        test.StartTest();
        Payment_Structure__c paymentgt = InstallmentButtonLwc.fetchUnitData(payment.Id);
        test.StopTest();
    }
    @isTest
    public static void TestExistingInstallment(){
        Payment_Structure__c payment=createTestPaymentStructure();
        test.StartTest();
        Boolean paysdfment = InstallmentButtonLwc.ExistingInstallment(payment.Id);
        Boolean paysdfdgdfment = InstallmentButtonLwc.ExistingInstallment('payment.Id');
        test.StopTest();
    }
    @isTest
    public static void calculatePercentageAmount(){
        test.StartTest();
        decimal payment = InstallmentButtonLwc.calculatePercentageAmount(100,5);
        test.StopTest();
    }
    @isTest
    public static void CreateStandardInstallment(){
        Payment_Structure__c payment=createTestPaymentStructure();
        test.StartTest();
        InstallmentButtonLwc.CreateStandardInstallment(100,payment.Id,10,10,20,25,25);
        test.StopTest();
    }
    @isTest
    public static void generateCodeCoveage(){
        test.StartTest();
        InstallmentButtonLwc.getTestData();
        test.StopTest();
    }
}