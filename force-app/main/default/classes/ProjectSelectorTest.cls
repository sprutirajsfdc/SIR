@isTest
public class ProjectSelectorTest {
    @isTest
    static void testGetActiveProjects() {
        // Create test projects
        Project__c proj1 = new Project__c(Name = 'Alpha Project');
        Project__c proj2 = new Project__c(Name = 'Beta Project');
        insert new List<Project__c>{ proj1, proj2 };

        // Call the method
        Test.startTest();
        List<Project__c> projects = ProjectSelector.getActiveProjects();
        Test.stopTest();

        // Verify the results
        System.assertNotEquals(null, projects, 'Returned list should not be null');
        System.assert(projects.size() >= 2, 'At least two projects should be returned');
        System.assertEquals('Alpha Project', projects[0].Name, 'First project should be Alpha Project');
        System.assertEquals('Beta Project', projects[1].Name, 'Second project should be Beta Project');
    }
}