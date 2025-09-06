@RestResource(urlMapping='/CallDetails/')
global with sharing class CallDetailsAPI {

    @HttpPost
    global static String doPost() {
        String requestBody = RestContext.request.requestBody.toString();
        CallDetailsWrapper req;

        try {
            // Deserialize the incoming JSON body into the wrapper class
            req = (CallDetailsWrapper) JSON.deserialize(requestBody, CallDetailsWrapper.class);
        } catch (Exception e) {
            return 'Deserialization Error: ' + e.getMessage() + ' | Raw Body: ' + requestBody;
        }

        try {
            // Prevent duplicate by Call_id
            List<Call_Detail__c> existing = [
                SELECT Id FROM Call_Detail__c WHERE Call_id__c = :req.Call_id LIMIT 1
            ];
            if (!existing.isEmpty()) {
                return 'Duplicate Call_id found. Record not created.';
            }

            // Map request data to Call_Detail__c fields
            Call_Detail__c call = new Call_Detail__c(
                Action__c = req.Action,
                Arabic_Transcript__c = req.Arabic_Transcript,
                Call_Date__c = parseDatetime(req.Call_Date),
                Call_Platform__c = req.Call_Platform,
                Call_id__c = req.Call_id,
                Category__c = req.Category,
                Category_Reason__c = req.Category_Reason,
                Direction__c = req.Direction,
                Duration__c = req.Duration,
                From_Name__c = req.From_Name,
                From_Number__c = req.From_Number,
                Q1__c = req.Q1,
                Q2__c = req.Q2,
                Q3__c = req.Q3,
                Q4__c = req.Q4,
                Q5__c = req.Q5,
                Q6__c = req.Q6,
                Q7__c = req.Q7,
                Q8__c = req.Q8,
                Q9__c = req.Q9,
                Q10__c = req.Q10,
                Q11__c = req.Q11,
                Recording_Content_URL__c = req.Recording_Content_URL,
                Recording_Id__c = req.Recording_Id,
                Recording_Link__c = req.Recording_Link,
                Result__c = req.Result,
                Sentiment_Anger__c = req.Sentiment_Anger,
                Sentiment_Frustation__c = req.Sentiment_Frustation,
                Sentiment_Happiness__c = req.Sentiment_Happiness,
                Sentiment_Neutrality__c = req.Sentiment_Neutrality,
                Sentiment_Sadness__c = req.Sentiment_Sadness,
                To_Name__c = req.To_Name,
                To_Number__c = req.To_Number,
                Transcript__c = req.Transcript,
                Transcript_Summary__c = req.Transcript_Summary,
                Type__c = req.Type
            );

            insert call;

            return 'Call Detail created successfully. Id: ' + call.Id;

        } catch (Exception e) {
            return 'Error during insert: ' + e.getMessage();
        }
    }

    // Helper method for parsing Datetime from ISO8601 string
    private static Datetime parseDatetime(String isoString) {
        if (String.isBlank(isoString)) return null;
        try {
            String formatted = isoString.replace('T', ' ').replace('Z', '');
            return Datetime.valueOfGmt(formatted);
        } catch (Exception ex) {
            return null;
        }
    }

    // Helper method for safely parsing Integer fields
    private static Integer parseInteger(Object value) {
        try {
            if (value == null) return null;
            if (value instanceof Integer) return (Integer) value;
            if (value instanceof String) return Integer.valueOf((String) value);
        } catch (Exception e) {
            return null;
        }
        return null;
    }
}