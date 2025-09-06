@isTest
public class ClientProfileControllerTest {

    @isTest
    static void testGetCallDetails() {

        // Create a Contact
        Contact testContact = new Contact(
            FirstName = 'Test',
            LastName = 'Contact',
            Email = 'test.contact@example.com',
            MobilePhone = '500000000',
            Country_Code__c ='971',
            Profile_Picture__c = 'https://profilepic.url/sample.jpg'
        );
        insert testContact;


        User testAgent = [SELECT Id from user Limit 1];

        // Create Call Detail record
        Call_Detail__c callDetail = new Call_Detail__c(
            Call_Date__c = DateTime.now(),
            Duration__c = '300',
            Transcript_Summary__c = 'Test summary',
            Sentiment_Anger__c = '0.1',
            Sentiment_Frustation__c = '0.2',
            Sentiment_Happiness__c = '0.3',
            Sentiment_Neutrality__c = '0.4',
            Sentiment_Sadness__c = '0.0',
            Direction__c = 'Outbound',
            Contact__c = testContact.Id,
            Agent__c = testAgent.Id
        );
        insert callDetail;

        // --- Test the Controller Method ---
        Test.startTest();
        Call_Detail__c result = ClientProfileController.getCallDetails(callDetail.Id);
        Test.stopTest();

        // --- Assertions ---
        System.assertNotEquals(null, result, 'Result should not be null');
        System.assertEquals(callDetail.Id, result.Id, 'Returned Id should match');
        System.assertEquals('Outbound', result.Direction__c, 'Direction should match');
        System.assertEquals('Test summary', result.Transcript_Summary__c, 'Transcript Summary should match');
        System.assertEquals('Test Contact', result.Contact__r.Name, 'Contact Name should match');
        System.assertEquals('test.contact@example.com', result.Contact__r.Email, 'Contact Email should match');
    
    }
}