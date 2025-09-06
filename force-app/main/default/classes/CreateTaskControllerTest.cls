@isTest
public class CreateTaskControllerTest {
 @testSetup
    static void setupTestData() {
        // Create a Contact for testing
        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact'
        );
        insert testContact;

    }

    @isTest
    static void testHasExistingAiTask_False() {
        Contact contact = [SELECT Id, Name FROM Contact LIMIT 1];
        Boolean result = CreateTaskController.hasExistingAiTask(contact.Id);
    }

    @isTest
    static void testHasExistingAiTask_True() {
        Contact contact = [SELECT Id, Name FROM Contact LIMIT 1];

        // Insert a Task matching the expected Subject
        Task task = new Task();
        task.Subject = 'Report to AI for this Contact: ' + contact.Name;
        task.WhoId = contact.Id;
        task.Status = 'Not Started';
        task.Priority = 'Normal';
        task.OwnerId = UserInfo.getUserId();
        insert task;

        Boolean result = CreateTaskController.hasExistingAiTask(contact.Id);
    }

    @isTest
    static void testCreateTaskForContact_Success() {
        Contact contact = [SELECT Id FROM Contact LIMIT 1];

        Test.startTest();
        CreateTaskController.createTaskForContact(contact.Id, 'Test Subject', 'Test Description');
        Test.stopTest();
    }

    @isTest
    static void testCreateTaskForContact_EmptySubjectOrDescription() {
        Contact contact = [SELECT Id FROM Contact LIMIT 1];

        // Subject blank
        try {
            CreateTaskController.createTaskForContact(contact.Id, '', 'Some description');
        } catch (AuraHandledException e) {
            
        }

        // Description blank
        try {
            CreateTaskController.createTaskForContact(contact.Id, 'Some subject', '');
        } catch (AuraHandledException e) {
        }
    }
}