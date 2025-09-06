@isTest
private class ContactHandlerTest {

    /**
     * Helper method to fetch RecordTypeId by DeveloperName.
     */
    private static Id getRecordTypeIdByDeveloperName(String developerName) {
        Map<String, Schema.RecordTypeInfo> rtMap = Schema.SObjectType.Contact.getRecordTypeInfosByDeveloperName();
        if (rtMap.containsKey(developerName)) {
            return rtMap.get(developerName).getRecordTypeId();
        } else {
            System.assert(false, 'RecordType with DeveloperName "' + developerName + '" not found.');
            return null;
        }
    }

    @isTest
    static void testHandleAfterInsert_NewPredefinedAccount() {
        // Ensure the predefined Account does NOT exist
        delete [SELECT Id FROM Account WHERE Name = 'Saudi Sotheby International Realty LLC'];

        Id b2cRecordTypeId = getRecordTypeIdByDeveloperName('B2C');

        Contact b2cContact = new Contact(
            LastName = 'B2C Contact - New Account',
            RecordTypeId = b2cRecordTypeId
        );
        insert b2cContact;

        Test.startTest();
        ContactHandler.handleAfterInsert(new List<Contact>{ b2cContact });
        Test.stopTest();

        // Check the Account was created
        Account acc = [SELECT Id FROM Account WHERE Name = 'Saudi Sotheby International Realty LLC' LIMIT 1];
        System.assertNotEquals(null, acc, 'Expected predefined Account to be created.');

        // Check the Contact was updated
        Contact updated = [SELECT Id, AccountId FROM Contact WHERE Id = :b2cContact.Id];
        System.assertEquals(acc.Id, updated.AccountId, 'Contact should be linked to predefined Account.');
    }

    @isTest
    static void testHandleAfterInsert_ExistingPredefinedAccount() {
        // Pre-create predefined account
        Account acc = new Account(Name = 'Saudi Sotheby International Realty LLC');
        insert acc;

        Id b2cRecordTypeId = getRecordTypeIdByDeveloperName('B2C');

        Contact contact = new Contact(
            LastName = 'B2C Contact - Existing Account',
            RecordTypeId = b2cRecordTypeId
        );
        insert contact;

        Test.startTest();
        ContactHandler.handleAfterInsert(new List<Contact>{ contact });
        Test.stopTest();

        Contact updated = [SELECT Id, AccountId FROM Contact WHERE Id = :contact.Id];
        System.assertEquals(acc.Id, updated.AccountId, 'Contact should be linked to existing Account.');
    }

    @isTest
    static void testHandleAfterInsert_NonB2CContact() {
        // Use a RecordType that is not B2C
        Id recordTypeId = null;

        for (Schema.RecordTypeInfo rt : Schema.SObjectType.Contact.getRecordTypeInfos()) {
            if (rt.getName() != 'B2C' && rt.isAvailable()) {
                recordTypeId = rt.getRecordTypeId();
                break;
            }
        }

        System.assertNotEquals(null, recordTypeId, 'Could not find a non-B2C RecordType for Contact.');

        Contact nonB2CContact = new Contact(
            LastName = 'Non-B2C Contact',
            RecordTypeId = recordTypeId
        );
        insert nonB2CContact;

        Test.startTest();
        ContactHandler.handleAfterInsert(new List<Contact>{ nonB2CContact });
        Test.stopTest();

        // Verify AccountId was not set
        Contact result = [SELECT Id, AccountId FROM Contact WHERE Id = :nonB2CContact.Id];
        System.assertEquals(null, result.AccountId, 'Non-B2C contact should not be linked to any Account.');
    }
}