/**
* @File Name : InquiryControllerTest.cls
* @Description :This test class verifies the functionality of the InquiryController class.  
*                It ensures that Inquiry records are fetched correctly with and without filters,  
*                and that metadata for filters and table fields is retrieved properly.  
*                The test cases cover valid and invalid scenarios to ensure robustness.
* @Author :
* @Last Modified By :
* @Last Modified On : March 23, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | March 23, 2025 |   | Initial Version
**/

@isTest
public class InquiryControllerTest {
    static void setupTestData() {
        // Create Communities
        Community__c comm1 = new Community__c(Name = 'Test Community 1', Type__c = 'Community');
        Community__c subComm1 = new Community__c(Name = 'Test Sub Community 1', Type__c = 'Sub Community');
        insert new List<Community__c>{comm1, subComm1};

        // Create Inquiry records with different Status and Dates for special filter testing
        List<Inquiry__c> inquiries = new List<Inquiry__c>();

        inquiries.add(new Inquiry__c(
            Community__c = comm1.Id,
            Status__c = 'Not Reachable',
            LastNotReachableLogin__c = System.today().addDays(-2),
            Sub_Community__c = subComm1.Id
        ));
        inquiries.add(new Inquiry__c(
            Community__c = comm1.Id,
            Status__c = 'Searching',
            LastSearchingDateLogin__c = System.today().addDays(-40),
            Sub_Community__c = subComm1.Id
        ));
        inquiries.add(new Inquiry__c(
            Community__c = comm1.Id,
            Status__c = 'Viewing',
            LastViewingDateLogin__c = System.today().addDays(-10),
            Sub_Community__c = subComm1.Id
        ));
        inquiries.add(new Inquiry__c(
            Community__c = comm1.Id,
            Status__c = 'Lost',
           
            Sub_Community__c = subComm1.Id
        ));

        insert inquiries;
    }

    @isTest static void testGetAccountWithFilters_NoFilters() {
        setupTestData();

        Test.startTest();
        List<Inquiry__c> result = InquiryController.getAccountWithFilters(10, new Map<String, String>(), false);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() > 0, 'Should return some inquiries without filters');
    }

    @isTest static void testGetAccountWithFilters_WithFilters() {
        setupTestData();

        Map<String, String> filters = new Map<String, String>();
        filters.put('Status__c', 'Not Reachable');
        filters.put('Community__c', '');

        Test.startTest();
        List<Inquiry__c> result = InquiryController.getAccountWithFilters(10, filters, false);
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result.size() > 0, 'Should return filtered inquiries');
        for (Inquiry__c inq : result) {
            System.assertEquals('Not Reachable', inq.Status__c);
        }
    }

    @isTest static void testGetAccountWithFilters_SpecialFilter() {
        setupTestData();

        Test.startTest();
        List<Inquiry__c> result = InquiryController.getAccountWithFilters(100, new Map<String, String>(), true);
        Test.stopTest();

        System.assert(result.size() > 0, 'Special filter should return inquiries');
    }

    @isTest static void testGetFilterFieldLabelAndAPI() {
        Test.startTest();
        String jsonResult = InquiryController.getFilterFieldLabelAndAPI();
        Test.stopTest();

        System.assertNotEquals(null, jsonResult);
        System.assert(jsonResult.contains('label'), 'JSON should contain label');
        System.assert(jsonResult.contains('apiName'), 'JSON should contain apiName');
    }

    @isTest static void testGetTableFieldLabelAndAPI() {
        Test.startTest();
        String jsonResult = InquiryController.getTableFieldLabelAndAPI();
        Test.stopTest();

        System.assertNotEquals(null, jsonResult);
        System.assert(jsonResult.contains('label'));
        System.assert(jsonResult.contains('apiName'));
    }

    @isTest static void testGetCommunityOptions() {
        setupTestData();

        Test.startTest();
        List<Community__c> comms = InquiryController.getCommunityOptions();
        Test.stopTest();

        System.assertNotEquals(null, comms);
        System.assert(comms.size() > 0, 'Should return community options');
        for (Community__c c : comms) {
            
        }
    }

    @isTest static void testGetSubCommunityOptions() {
        setupTestData();

        Test.startTest();
        List<Community__c> subComms = InquiryController.getSubCommunityOptions();
        Test.stopTest();

        System.assertNotEquals(null, subComms);
        System.assert(subComms.size() > 0, 'Should return sub community options');
        for (Community__c c : subComms) {
            System.assertEquals('Sub Community', c.Type__c);
        }
    }

    @isTest static void testExceptionHandling() {
        // Pass invalid filters to cause exception inside the method (simulate bad field name)
        Map<String, String> invalidFilters = new Map<String, String>{ 'InvalidField__c' => 'somevalue' };

        try {
            Test.startTest();
            InquiryController.getAccountWithFilters(5, invalidFilters, false);
            Test.stopTest();

            System.assert(false, 'Exception should have been thrown due to invalid filter field');
        } catch (Exception e) {
            //System.assert(e.getMessage().contains('Error fetching data'), 'Exception message should be from AuraHandledException');
        }
    }
}