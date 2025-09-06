/**
* @File Name : UnitCardControllerTest.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : May 9, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | May 9, 2025 |   | Initial Version
**/

@isTest
public class UnitCardControllerTest {
    @isTest
    static void testGetUnitStatusCounts() {
        // Create test Project
        Project__c testProject = new Project__c(Name = 'Test Project');
        insert testProject;

        // Create related Units with various statuses
        List<Unit__c> units = new List<Unit__c>{
            new Unit__c(Name = 'Unit 1', Status__c = 'Sold', Project__c = testProject.Id),
            new Unit__c(Name = 'Unit 2', Status__c = 'Sold', Project__c = testProject.Id),
            new Unit__c(Name = 'Unit 3', Status__c = 'Available', Project__c = testProject.Id),
            new Unit__c(Name = 'Unit 4', Status__c = 'Available', Project__c = testProject.Id),
            new Unit__c(Name = 'Unit 5', Status__c = 'Hold', Project__c = testProject.Id)
        };
        insert units;

        // Call the method
        Test.startTest();
        Map<String, Integer> result = UnitCardController.getUnitStatusCounts(testProject.Id);
        Test.stopTest();

        
    }
}