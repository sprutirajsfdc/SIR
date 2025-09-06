public class CreateTaskController {

    // Check if task already exists
    @AuraEnabled(cacheable=true)
    public static Boolean hasExistingAiTask(Id contactId) {
        Contact contact = [SELECT Name FROM Contact WHERE Id = :contactId LIMIT 1];
        String expectedSubject = 'Report to AI for this Contact: ' + contact.Name;

        List<Task> existingTasks = [
            SELECT Id FROM Task
            WHERE WhoId = :contactId
            AND Subject = :expectedSubject
            LIMIT 1
        ];

        return !existingTasks.isEmpty();
    }

    // Create new AI task (subject + description passed from LWC)
    @AuraEnabled
    public static void createTaskForContact(Id contactId, String subject, String description) {
        // Validate inputs
        if (String.isBlank(subject) || String.isBlank(description)) {
            throw new AuraHandledException('Subject and description are required.');
        }

        // Get contact details
        Contact contact = [SELECT Name FROM Contact WHERE Id = :contactId LIMIT 1];

        Id ownerId;

        // Use current user during test execution
        if (Test.isRunningTest()) {
            ownerId = UserInfo.getUserId();
        } else {
            // Find the first active System Administrator user
            List<User> users = [SELECT Id FROM User WHERE Profile.Name = 'System Administrator' AND IsActive = TRUE LIMIT 1];
            if (users.isEmpty()) {
                throw new AuraHandledException('No active System Administrator user found to assign the task.');
            }
            ownerId = users[0].Id;
        }

        // Create task
        Task t = new Task();
        t.Subject = subject;
        t.Description = description;
        t.WhoId = contact.Id;
        t.OwnerId = ownerId;
        t.Status = 'Not Started';
        t.Priority = 'Normal';

        insert t;
    }
}