public class CalloutAndInsertAnywhere {

    @future(callout=true)
    public static void executeAnywhereCallout(List<String> listingRecordIDs) {
        if (listingRecordIDs == null || listingRecordIDs.isEmpty()) {
            System.debug('No Listing IDs provided.');
            return;
        }

        for (String listingRecordID : listingRecordIDs) {
            try {
                Wrapper_Anywhere objWrap = IntegrationHelper_Anywhere.publishListing(listingRecordID, 'Update');

                if (objWrap == null || String.isBlank(objWrap.requestBody)) {
                    System.debug('Request body is null or blank for Listing ID: ' + listingRecordID);
                    continue;
                }

                calloutToAnywhere(objWrap.methodName, objWrap.requestBody, objWrap.listingType, objWrap.providerIdentifier, listingRecordID);

            } catch (Exception e) {
                logError('executeAnywhereCallout', '', '', 'CalloutAndInsertAnywhere', 'Error', '', listingRecordID, 'Exception in executeAnywhereCallout', e.getMessage());
            }
        }
    }

    public  static String getToken() {
        System.debug('Fetching token...');
        Anywhere_Dash__mdt config = [
            SELECT clientId__c, clientSecret__c, endpoint__c, scope__c
            FROM Anywhere_Dash__mdt
            WHERE DeveloperName = 'Token_Dash_Sandbox_Salesforce_Sandbox'
            LIMIT 1
        ];

        if (config == null || String.isBlank(config.clientId__c) || String.isBlank(config.clientSecret__c) ||
            String.isBlank(config.endpoint__c) || String.isBlank(config.scope__c)) {
            System.debug('Configuration missing for token generation.');
            return null;
        }

        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(config.endpoint__c);
        req.setHeader('Authorization', 'Basic ' + EncodingUtil.base64Encode(Blob.valueOf(config.clientId__c + ':' + config.clientSecret__c)));
        req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        req.setBody('grant_type=client_credentials&scope=' + config.scope__c);

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            TokenResponseAnywhere token = (TokenResponseAnywhere) JSON.deserialize(res.getBody(), TokenResponseAnywhere.class);
            return token.access_token;
        }
        return null;
    }

    public static void calloutToAnywhere(String methodName, String requestBody, String developerName, String providerIdentifier, String listingId) {
        if (String.isBlank(methodName) || String.isBlank(requestBody) || String.isBlank(developerName)) {
            System.debug('Invalid parameters for callout.');
            return;
        }

        try {
            Anywhere_Dash__mdt config = [
                SELECT endpoint__c, apiKey__c
                FROM Anywhere_Dash__mdt
                WHERE DeveloperName = :developerName
                LIMIT 1
            ];

            Anywhere_Token_Information__c tokenRecord = [
                SELECT Token__c, Generated_On__c
                FROM Anywhere_Token_Information__c
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];

            String token = validateAndRefreshToken(tokenRecord);
            if (String.isBlank(token)) {
                System.debug('Token is missing. Cannot proceed with callout.');
                return;
            }

            HttpRequest req = new HttpRequest();
            req.setMethod(methodName);
            req.setEndpoint(methodName == 'PUT' && String.isNotBlank(providerIdentifier) ? config.endpoint__c + '/' + providerIdentifier + '?idType=providerid' : config.endpoint__c);
            req.setHeader('Authorization', 'Bearer ' + token);
            req.setHeader('apiKey', config.apiKey__c);
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('x-hous-version', 'v4.0');
            req.setTimeout(90000);
            req.setBody(requestBody);

            Http http = new Http();
            HttpResponse res = http.send(req);

            createAndInsertLog(methodName, requestBody, res.getBody(), 'Outbound', 'CalloutAndInsertAnywhere', res.getStatusCode() == 201 || res.getStatusCode() == 204 ? 'Success' : 'Error', String.valueOf(res.getStatusCode()), listingId);

        } catch (Exception e) {
            System.debug('Error during calloutToAnywhere: ' + e.getMessage());
            logError('calloutToAnywhere', '', '', 'CalloutAndInsertAnywhere', 'Error', '', listingId, 'Exception in callout', e.getMessage());
        }
    }

    public static String validateAndRefreshToken(Anywhere_Token_Information__c tokenRecord) {
        if (tokenRecord == null) return getToken();

        Long hoursElapsed = (DateTime.now().getTime() - tokenRecord.Generated_On__c.getTime()) / (1000 * 60 * 60);

        if (hoursElapsed >= 1) {
            tokenRecord.Token__c = getToken();
            tokenRecord.Generated_On__c = DateTime.now();
            update tokenRecord;
        }
        return tokenRecord.Token__c;
    }

    public static void createAndInsertLog(String method, String request, String response, String type, String source, String status, String statusCode, String listingId) {
        Integration_Log__c log = new Integration_Log__c();
        log.Method__c = method;
        log.Request_Body__c = trimToMaxSize(request);
        log.Response_Body__c = trimToMaxSize(response);
        log.Type__c = type;
        log.Source_Class__c = source;
        log.Status__c = status;
        log.Status_Code__c = statusCode;
        log.Listing__c = listingId;

        insert log;
    }

    public static void logError(String method, String request, String response, String source, String status, String statusCode, String listingId, String errorType, String errorMsg) {
        Integration_Log__c log = new Integration_Log__c();
        log.Method__c = method;
        log.Request_Body__c = request;
        log.Response_Body__c = response;
        log.Source_Class__c = source;
        log.Status__c = status;
        log.Status_Code__c = statusCode;
        log.Listing__c = listingId;
        log.Error_Type__c = errorType;
        log.Error_Message__c = errorMsg;

        insert log;
    }

    public static String trimToMaxSize(String input) {
        Integer maxSize = 32768;
        return (input != null && input.length() > maxSize) ? input.substring(0, maxSize) : input;
    }
}