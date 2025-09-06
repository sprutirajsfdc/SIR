public with sharing class ContactVerificationController {

    @AuraEnabled(cacheable=true)
    public static List<Contact> getContactsFromInquiry(Id inquiryId) {
        Inquiry__c inquiry = [
            SELECT Id, Contact__c, B2B_Agent__c, X3rd_Party_Agency_Clients__c,
                Contact__r.Id, Contact__r.FirstName, Contact__r.LastName,
                Contact__r.Phone_Verified__c, Contact__r.Email_Id_Verified__c,
                B2B_Agent__r.Id, B2B_Agent__r.FirstName, B2B_Agent__r.LastName,
                B2B_Agent__r.Phone_Verified__c, B2B_Agent__r.Email_Id_Verified__c,
                X3rd_Party_Agency_Clients__r.Id, X3rd_Party_Agency_Clients__r.FirstName,
                X3rd_Party_Agency_Clients__r.LastName,
                X3rd_Party_Agency_Clients__r.Phone_Verified__c, X3rd_Party_Agency_Clients__r.Email_Id_Verified__c
            FROM Inquiry__c
            WHERE Id = :inquiryId
            LIMIT 1
        ];

        List<Contact> contacts = new List<Contact>();

        if (inquiry.Contact__c != null) {
            contacts.add(inquiry.Contact__r);
        }
        if (inquiry.B2B_Agent__c != null) {
            contacts.add(inquiry.B2B_Agent__r);
        }
        if (inquiry.X3rd_Party_Agency_Clients__c != null) {
            contacts.add(inquiry.X3rd_Party_Agency_Clients__r);
        }

        return contacts;
    }

    @AuraEnabled
    public static void updateContactVerification(Id contactId, String phoneStatus, String emailStatus) {
        Contact c = new Contact(Id = contactId);
        c.Phone_Verified__c = phoneStatus;
        c.Email_Id_Verified__c = emailStatus;
        update c;
    }
}