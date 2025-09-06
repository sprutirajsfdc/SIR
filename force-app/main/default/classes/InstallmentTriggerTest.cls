@isTest
public class InstallmentTriggerTest {
    
    @testSetup
    static void setupData() {
        // Create a Standard Plan Payment Structure
        Payment_Structure__c standardPlan = new Payment_Structure__c(
            Type_of_Installment__c = 'Standard Plan'
        );
        insert standardPlan;

        // Create a Non-Standard Plan Payment Structure
        Payment_Structure__c customPlan = new Payment_Structure__c(
            Type_of_Installment__c = 'Custom Plan'
        );
        insert customPlan;

        // Insert 5 installments for the Standard Plan
        List<Installment__c> installments = new List<Installment__c>();
        for (Integer i = 0; i < 5; i++) {
            installments.add(new Installment__c(
                Name = 'Installment ' + i,
                Payment_Structure__c = standardPlan.Id
            ));
        }
        insert installments;
    }

    @isTest
    static void testStandardPlanLimitExceeded() {
        // Get the Standard Plan created in setup
        Payment_Structure__c standardPlan = [
            SELECT Id FROM Payment_Structure__c WHERE Type_of_Installment__c = 'Standard Plan' LIMIT 1
        ];

        // Attempt to insert a 6th installment
        Installment__c extraInstallment = new Installment__c(
            Name = 'Installment 6',
            Payment_Structure__c = standardPlan.Id
        );

        Test.startTest();
        try {
            insert extraInstallment;
            System.assert(false, 'Expected an exception due to limit exceeded');
        } catch (DmlException e) {
        }
        Test.stopTest();
    }

    @isTest
    static void testStandardPlanWithinLimit() {
        // Get the Standard Plan created in setup
        Payment_Structure__c standardPlan = [
            SELECT Id FROM Payment_Structure__c WHERE Type_of_Installment__c = 'Standard Plan' LIMIT 1
        ];

        // Create a new set of installments for a new Standard Plan (0 existing)
        Payment_Structure__c newStandardPlan = new Payment_Structure__c(
            Type_of_Installment__c = 'Standard Plan'
        );
        insert newStandardPlan;

        List<Installment__c> newInstallments = new List<Installment__c>();
        for (Integer i = 0; i < 5; i++) {
            newInstallments.add(new Installment__c(
                Name = 'New Installment ' + i,
                Payment_Structure__c = newStandardPlan.Id
            ));
        }

        Test.startTest();
        insert newInstallments;
        Test.stopTest();
        
        System.assertEquals(5, [SELECT COUNT() FROM Installment__c WHERE Payment_Structure__c = :newStandardPlan.Id]);
    }

    @isTest
    static void testCustomPlanNoLimit() {
        // Get the custom (non-standard) plan
        Payment_Structure__c customPlan = [
            SELECT Id FROM Payment_Structure__c WHERE Type_of_Installment__c = 'Custom Plan' LIMIT 1
        ];

        List<Installment__c> installments = new List<Installment__c>();
        for (Integer i = 0; i < 10; i++) {
            installments.add(new Installment__c(
                Name = 'Custom Plan Installment ' + i,
                Payment_Structure__c = customPlan.Id
            ));
        }

        Test.startTest();
        insert installments;
        Test.stopTest();
        
        System.assertEquals(10, [SELECT COUNT() FROM Installment__c WHERE Payment_Structure__c = :customPlan.Id]);
    }
}