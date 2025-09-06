@isTest
private class ContactHandler_Test {

    // Test data setup: Predefined Account Name
    private static final String PREDEFINED_ACCOUNT_NAME = 'Saudi Sotheby International Realty LLC';

    // Test scenario 1: Predefined Account already exists
    @isTest
    static void testHandleAfterInsert_AccountExists() {
        // --- Test Setup ---
        // 1. Create the predefined Account before the Contacts are inserted
        //    This simulates the scenario where the Account already exists in the org.
        Account existingAccount = new Account(Name = PREDEFINED_ACCOUNT_NAME);
        insert existingAccount;

        // 2. Create a list of test Contacts without an AccountId
        List<Contact> testContacts = new List<Contact>();
        testContacts.add(new Contact(FirstName = 'Test1', LastName = 'Contact1', Email = 'test1@example.com'));
        testContacts.add(new Contact(FirstName = 'Test2', LastName = 'Contact2', Email = 'test2@example.com'));

        // --- Execute ---
        // Use Test.startTest() and Test.stopTest() to ensure governor limits are reset
        // and asynchronous operations (if any) complete.
        Test.startTest();

        // Call the handler method directly, simulating an 'after insert' trigger context
        ContactHandler.handleAfterInsert(testContacts);

        Test.stopTest();

        // --- Assertions ---
        // 1. Verify that the Contacts were updated with the correct AccountId
        List<Contact> updatedContacts = [SELECT Id, AccountId FROM Contact WHERE Id IN :testContacts];


        for (Contact con : updatedContacts) {
            System.assertEquals(existingAccount.Id, con.AccountId, 'Contact should be linked to the existing predefined Account.');
        }

        // 2. Verify that no duplicate Account was created
        List<Account> accountsAfterTest = [SELECT Id FROM Account WHERE Name = :PREDEFINED_ACCOUNT_NAME];
        System.assertEquals(1, accountsAfterTest.size(), 'Only one predefined Account should exist.');
        System.assertEquals(existingAccount.Id, accountsAfterTest[0].Id, 'The original predefined Account should have been used.');
    }

    // Test scenario 2: Predefined Account does NOT exist initially
    @isTest
    static void testHandleAfterInsert_AccountDoesNotExist() {
        // --- Test Setup ---
        // In this scenario, we do NOT create the predefined Account beforehand.
        // The handler method should create it.

        // Create a list of test Contacts without an AccountId
        List<Contact> testContacts = new List<Contact>();
        testContacts.add(new Contact(FirstName = 'Test3', LastName = 'Contact3', Email = 'test3@example.com'));
        testContacts.add(new Contact(FirstName = 'Test4', LastName = 'Contact4', Email = 'test4@example.com'));

        // --- Execute ---
        Test.startTest();

        // Call the handler method directly
        ContactHandler.handleAfterInsert(testContacts);

        Test.stopTest();

        // --- Assertions ---
        // 1. Verify that the predefined Account was created
        List<Account> createdAccounts = [SELECT Id, Name FROM Account WHERE Name = :PREDEFINED_ACCOUNT_NAME];
        System.assertEquals(1, createdAccounts.size(), 'A new predefined Account should have been created.');
        Account newPredefinedAccount = createdAccounts[0];
        System.assertEquals(PREDEFINED_ACCOUNT_NAME, newPredefinedAccount.Name, 'The created Account should have the correct name.');

        // 2. Verify that the Contacts were updated with the newly created AccountId
        List<Contact> updatedContacts = [SELECT Id, AccountId FROM Contact WHERE Id IN :testContacts];


        for (Contact con : updatedContacts) {
            System.assertEquals(newPredefinedAccount.Id, con.AccountId, 'Contact should be linked to the newly created predefined Account.');
        }
    }
}