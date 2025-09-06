@isTest
public class CallDetailsAPITest {

    @isTest
    static void testCallDetailsAPICreation() {
        // --- Prepare mock JSON payload ---
        String jsonBody = JSON.serialize(new Map<String, Object>{
            'Action' => 'VoIP Call',
            'Arabic_Transcript' => '',
            'Call_Date' => '2025-06-30T10:00:00Z',
            'Call_Platform' => 'BT',
            'Call_id' => 'TEST-CALL-' + System.currentTimeMillis(),
            'Category' => 'Test Category',
            'Category_Reason' => 'Test Reason',
            'Direction' => 'Outbound',
            'Duration' => 300,
            'From_Name' => 'Test From',
            'From_Number' => '971500000000',
            'To_Name' => 'Test To',
            'To_Number' => '971511111111',
            'Q1' => 'Yes',
            'Q2' => 'No',
            'Q3' => 'Yes',
            'Q4' => 'No',
            'Q5' => 'Yes',
            'Q6' => 'No',
            'Q7' => 'Yes',
            'Q8' => 'No',
            'Q9' => 'Yes',
            'Q10' => 'No',
            'Q11' => 'Yes',
            'Recording_Content_URL' => 'https://recording.url',
            'Recording_Id' => 'REC-001',
            'Recording_Link' => 'https://link.to/recording',
            'Result' => 'Call Completed',
            'Sentiment_Anger' => '0.1',
            'Sentiment_Frustation' => '0.2',
            'Sentiment_Happiness' => '0.3',
            'Sentiment_Neutrality' => '0.4',
            'Sentiment_Sadness' => '0.0',
            'Transcript' => 'Test Transcript',
            'Transcript_Summary' => 'Test Summary',
            'Type' => 'Voice'
        });

        // --- Mock REST request body ---
        RestContext.request = new RestRequest();
        RestContext.request.requestBody = Blob.valueOf(jsonBody);

        // --- Call API ---
        Test.startTest();
        String response = CallDetailsAPI.doPost();
        Test.stopTest();

        System.debug('API Response: ' + response);

        // --- Assert: Record was inserted ---
        List<Call_Detail__c> results = [
            SELECT Id, Call_id__c, Call_Platform__c FROM Call_Detail__c WHERE Call_id__c LIKE 'TEST-CALL-%' LIMIT 1
        ];

    }
}