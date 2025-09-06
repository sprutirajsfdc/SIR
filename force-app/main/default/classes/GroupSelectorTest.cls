/**
* @File Name : GroupSelectorTest.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : August 6, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 6, 2025 |   | Initial Version
**/

@isTest
public class GroupSelectorTest {
    @isTest
    static void testGetAssignmentGroups() {
        // Create test data
        Assignment_Group__c ag1 = new Assignment_Group__c(Name = 'Group A');
        Assignment_Group__c ag2 = new Assignment_Group__c(Name = 'Group B');
        insert new List<Assignment_Group__c>{ ag1, ag2 };

        // Call the method
        Test.startTest();
        List<Assignment_Group__c> result = GroupSelector.getAssignmentGroups();
        Test.stopTest();

     
    }
}