/**
 * @description This handler class manages logic related to Contact records,
 * specifically after they are inserted. Its primary function is to
 * associate newly created Contacts with a predefined Account.
 *
 * @author Your Name / Team Name (Optional)
 * @date June 4, 2025 (or actual date)
 */
/** PLEASE DO NOT CHANGE THE CODE WITH OUT INFORMED OR NECESSARY APPROVAL **/
public class ContactHandler {

    public static void handleAfterInsert(List<Contact> newContacts) {
        String predefinedAccountName = 'Saudi Sotheby International Realty LLC';

        // 1. Get the Record Type ID for 'B2C'
        Id b2cRecordTypeId = Schema.SObjectType.Contact.getRecordTypeInfosByName().get('B2C')?.getRecordTypeId();

        if (b2cRecordTypeId == null) {
            System.debug('Error: B2C Contact Record Type not found. Aborting contact update.');
            return; // Exit if the record type doesn't exist
        }

        List<Account> predefinedAccounts = [SELECT Id FROM Account WHERE Name = :predefinedAccountName LIMIT 1];
        Account predefinedAccount;

        if (predefinedAccounts.isEmpty()) {
            predefinedAccount = new Account(Name = predefinedAccountName);
            try {
                insert predefinedAccount;
                System.debug('New Account created: ' + predefinedAccount.Id);
            } catch (DmlException e) {
                System.debug('Error creating predefined Account: ' + e.getMessage());
                // Consider adding error handling or rethrowing
                return; // Stop processing if account creation fails
            }
        } else {
            predefinedAccount = predefinedAccounts[0];
            System.debug('Using existing Account: ' + predefinedAccount.Id);
        }

        List<Contact> contactsToUpdate = new List<Contact>();

        for (Contact con : newContacts) {
            // Check if the contact's RecordTypeId matches the B2C Record Type ID
            if (con.RecordTypeId == b2cRecordTypeId) {
                System.debug('Processing B2C Contact from Trigger.new with ID: ' + con.Id);

                // Create new SObject instance with ID and set AccountId
                Contact contactForUpdate = new Contact(Id = con.Id);
                contactForUpdate.AccountId = predefinedAccount.Id;
                contactsToUpdate.add(contactForUpdate);

                System.debug('B2C Contact added to contactsToUpdate list with ID: ' + contactForUpdate.Id + ' and AccountId: ' + contactForUpdate.AccountId);
            } else {
                System.debug('Skipping Contact ' + con.Id + ' as its Record Type is not B2C.');
            }
        }

        if (!contactsToUpdate.isEmpty()) {
            System.debug('Attempting to update ' + contactsToUpdate.size() + ' B2C Contacts.');
            for (Contact c : contactsToUpdate) {
                System.debug('Final check before update: Contact ID = ' + c.Id + ', AccountId = ' + c.AccountId);
            }

            try {
                update contactsToUpdate;
                System.debug('B2C Contacts updated successfully!');
            } catch (DmlException e) {
                System.debug('*** DML EXCEPTION DURING B2C CONTACT UPDATE: ' + e.getMessage());
                System.debug('*** Stack Trace: ' + e.getStackTraceString());
            }
        } else {
            System.debug('No B2C contacts to update.');
        }
    }
}