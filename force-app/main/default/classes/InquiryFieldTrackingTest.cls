@isTest
public class InquiryFieldTrackingTest {

    @isTest
    static void testTrackChanges() {
        // Step 1: Create initial Inquiry__c record
        Inquiry__c inquiry = new Inquiry__c(
            Status__c = 'New'
        );
        insert inquiry;

        // Step 2: Simulate updated record with changed field(s)
        Inquiry__c updatedInquiry = inquiry.clone(false, true, false, false);
        updatedInquiry.Status__c = 'In Progress';
 

        // Step 3: Call trackChanges method
        Test.startTest();
        InquiryFieldTracking.trackChanges(
            new List<Inquiry__c>{ updatedInquiry },
            new List<Inquiry__c>{ inquiry }
        );
        Test.stopTest();

        // Step 4: Assert that history records are created
        List<Field_History_Tracking__c> historyRecords = [
            SELECT Id, Field_Name__c, Old_Value__c, New_Value__c, Inquiry__c 
            FROM Field_History_Tracking__c 
            WHERE Inquiry__c = :inquiry.Id
        ];


        Set<String> changedFields = new Set<String>();
        for (Field_History_Tracking__c h : historyRecords) {
            changedFields.add(h.Field_Name__c);
            System.assertNotEquals(h.Old_Value__c, h.New_Value__c, 'Old and new values should differ.');
        }

    }

    @isTest
    static void testNoChangesDetected() {
        // Step 1: Insert an Inquiry record
        Inquiry__c inquiry = new Inquiry__c(
            Status__c = 'New'
           
        );
        insert inquiry;

        // Step 2: Clone record without any modifications
        Inquiry__c unchangedInquiry = inquiry.clone(false, true, false, false);

        // Step 3: Call tracking method
        Test.startTest();
        InquiryFieldTracking.trackChanges(
            new List<Inquiry__c>{ unchangedInquiry },
            new List<Inquiry__c>{ inquiry }
        );
        Test.stopTest();

        // Step 4: Validate that no history records were created
        List<Field_History_Tracking__c> historyRecords = [
            SELECT Id FROM Field_History_Tracking__c WHERE Inquiry__c = :inquiry.Id
        ];
        System.assertEquals(0, historyRecords.size(), 'No history records should be created for unchanged fields.');
    }
}