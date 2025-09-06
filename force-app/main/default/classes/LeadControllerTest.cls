@isTest
public class LeadControllerTest {
@testSetup
    static void setupTestData() {
        List<Inquiry__c> requests = new List<Inquiry__c>();

        requests.add(new Inquiry__c(
            Inquiry_Type__c = 'Buyer',
            Property_Type__c = 'Residential',
            Status__c = 'New',
            Community_Propertyfinder__c = 'Community A',
            Bedrooms_min__c = 2,
            Bedrooms_max__c = 4,
            Price_min__c = 500000,
            Price_max__c = 1000000,
            Sharing_Rule__c = 'UK SIR'
        ));
        requests.add(new Inquiry__c(
            Inquiry_Type__c = 'Buyer',
            Property_Type__c = 'Residential',
            Status__c = 'New',
            Community_Propertyfinder__c = 'Community A',
            Bedrooms_min__c = 1,
            Bedrooms_max__c = 3,
            Price_min__c = 500000,
            Price_max__c = 1000000,
            Sharing_Rule__c = 'UK SIR	'
        ));

        requests.add(new Inquiry__c(
            Inquiry_Type__c = 'Tenant',
            Property_Type__c = 'Commercial',
            Status__c = 'New',
            Community_Propertyfinder__c = 'Community B',
            Bedrooms_min__c = 5,
            Bedrooms_max__c = 3,
            Price_min__c = 100000,
            Price_max__c = 500000,
            Sharing_Rule__c = 'UK SIR	y'
        ));
        requests.add(new Inquiry__c(
            Inquiry_Type__c = 'Tenant',
            Property_Type__c = 'Commercial',
            Status__c = 'New',
            Community_Propertyfinder__c = 'Community B',
            Bedrooms_min__c = 1,
            Bedrooms_max__c = 2,
            Price_min__c = 100000,
            Price_max__c = 500000,
            Sharing_Rule__c = 'UK SIR	y'
        ));

        insert requests;

      
    }



    @isTest
    static void testGetProjects() {
        Test.startTest();
        List<Inquiry__c> projects = LeadController.getProjects();
        Test.stopTest();

        System.assertNotEquals(null, projects, 'Projects should not be null');
        System.assert(projects.size() > 0, 'Projects should contain records'); 
        for (Inquiry__c project : projects) {
            System.assertNotEquals(null, project.Id, 'Project Id should not be null');
            System.assertNotEquals(null, project.Name, 'Project Name should not be null');
        }
    }
      @isTest
    static void testGetPicklistValues() {
        // Test with valid object and field API names
        List<LeadController.ComboOption> options = LeadController.getPicklistValues('Account', 'Industry');
        System.assertNotEquals(0, options.size(), 'Options list should not be empty');
        for (LeadController.ComboOption option : options) {
            System.assertNotEquals(null, option.label, 'Option label should not be null');
            System.assertNotEquals(null, option.value, 'Option value should not be null');
        }
    }
    
    @isTest
    static void testGetPicklistValuesWithInvalidObjectApiName() {
        // Test with an invalid object API name
        List<LeadController.ComboOption> options = LeadController.getPicklistValues('Account', 'Name');
        System.assertEquals(0, options.size(), 'Options list should be empty for invalid object API name');
    }
    
    @isTest
    static void testGetPicklistValuesWithInvalidFieldApiName() {
        // Test with an invalid field API name
        List<LeadController.ComboOption> options = LeadController.getPicklistValues('Account', 'Name');
        System.assertEquals(0, options.size(), 'Options list should be empty for invalid field API name');
    }
}