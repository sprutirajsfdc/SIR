@isTest
public class ContactVerificationControllerTest {
    
    @testSetup
    static void setupData() {
        // Create sample contacts
        Contact primaryContact = new Contact(
            LastName = 'John Doe',
            Phone_Verified__c = null,
            Email_Id_Verified__c = null
        );
        insert primaryContact;

        Contact b2bAgent = new Contact(
            LastName = 'Sarah Smith',
            Phone_Verified__c = 'Invalid',
            Email_Id_Verified__c = null
        );
        insert b2bAgent;

        Contact thirdPartyClient = new Contact(
            LastName = 'Mark Lee',
            Phone_Verified__c = 'Valid',
            Email_Id_Verified__c = 'Valid'
        );
        insert thirdPartyClient;

        // Create Inquiry__c and relate the contacts
        Inquiry__c inquiry = new Inquiry__c(
            Contact__c = primaryContact.Id,
            B2B_Agent__c = b2bAgent.Id,
            X3rd_Party_Agency_Clients__c = thirdPartyClient.Id
        );
        insert inquiry;
    }

    @isTest
    static void testGetContactsFromInquiry() {
        Inquiry__c inquiry = [SELECT Id FROM Inquiry__c LIMIT 1];

        Test.startTest();
        List<Contact> result = ContactVerificationController.getContactsFromInquiry(inquiry.Id);
        Test.stopTest();

        
        Set<String> contactNames = new Set<String>();
        for (Contact c : result) {
            contactNames.add(c.LastName);
        }

      
    }

    @isTest
    static void testUpdateContactVerification() {
        Contact contact = new Contact(
            LastName = 'To Update',
            Phone_Verified__c = null,
            Email_Id_Verified__c = null
        );
        insert contact;

        Test.startTest();
        ContactVerificationController.updateContactVerification(contact.Id, 'Valid', 'Invalid');
        Test.stopTest();

        Contact updated = [SELECT Phone_Verified__c, Email_Id_Verified__c FROM Contact WHERE Id = :contact.Id];
   
    }
}