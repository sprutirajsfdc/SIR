public class IntegrationHelper_Anywhere {

    public static Anywhere_Token_Information__c objToken;

    public static final Integer MAX_SIZE = 32768;
    public static final Integer TOKEN_EXPIRY_HOURS = 1;

    public static Boolean isBlank(String str) {
        return str == null || str.trim() == '';
    }

    public static String getToken() {
        Anywhere_Dash__mdt config = [
            SELECT clientId__c, clientSecret__c, endpoint__c, scope__c
            FROM Anywhere_Dash__mdt
            WHERE DeveloperName = 'Token_Dash_Sandbox_Salesforce_Sandbox'
            LIMIT 1
        ];

        if (config == null || isBlank(config.clientId__c) || isBlank(config.clientSecret__c) || isBlank(config.endpoint__c) || isBlank(config.scope__c)) {
            return '';
        }

        String auth = EncodingUtil.base64Encode(Blob.valueOf(config.clientId__c + ':' + config.clientSecret__c));

        HttpRequest req = new HttpRequest();
        req.setMethod('POST');
        req.setEndpoint(config.endpoint__c);
        req.setHeader('Authorization', 'Basic ' + auth);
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

    public static String fetchToken() {
    objToken = [
        SELECT Id, Token__c, Generated_On__c
        FROM Anywhere_Token_Information__c
        ORDER BY CreatedDate DESC
        LIMIT 1
    ];

    if (objToken == null) return getToken();

    Long hoursDiff = (DateTime.now().getTime() - objToken.Generated_On__c.getTime()) / (1000 * 60 * 60);

    if (hoursDiff >= TOKEN_EXPIRY_HOURS) {
        // Fetch new token
        String newToken = getToken();
        // Update token OUTSIDE callout if needed
        if (!Test.isRunningTest()) { 
            objToken.Token__c = newToken;
            objToken.Generated_On__c = DateTime.now();
            update objToken;
        } else {
            // In test context, avoid DML
            objToken.Token__c = newToken;
            objToken.Generated_On__c = DateTime.now();
        }
    }
    return objToken.Token__c;
}


    public static Integration_Log__c createIntegrationLogs(String method, String reqBody, String respBody,
                                                            String integrationType, String source, String status, 
                                                            String statusCode, String listingId) {
        Integration_Log__c log = new Integration_Log__c();
        log.Method__c = method;
        log.Request_Body__c = (reqBody.length() > MAX_SIZE) ? reqBody.substring(0, MAX_SIZE) : reqBody;
        log.Response_Body__c = (respBody.length() > MAX_SIZE) ? respBody.substring(0, MAX_SIZE) : respBody;
        log.Source_Class__c = source;
        log.Status__c = status;
        log.Status_Code__c = statusCode;
        log.Type__c = integrationType;
        if (!isBlank(listingId)) log.Listing__c = listingId;
        return log;
    }

    public static Boolean calloutToAnywhere(String methodName, String requestBody, String developerName, String providerIdentifier, String listingId) {
    if (isBlank(methodName) || isBlank(requestBody) || isBlank(developerName)) {
        return false;
    }

    Anywhere_Dash__mdt config = [
       SELECT clientId__c, clientSecret__c, endpoint__c, scope__c,DeveloperName,MasterLabel,apiKey__c
            FROM Anywhere_Dash__mdt
        WHERE DeveloperName = :developerName
        LIMIT 1
    ];

    if (config == null || isBlank(config.clientId__c) || isBlank(config.clientSecret__c) || isBlank(config.endpoint__c)) {
        return false;
    }

    String token = fetchToken();
    if (isBlank(token)) {
        return false;
    }

    HttpRequest req = new HttpRequest();
    req.setMethod(methodName);
    req.setEndpoint(methodName == 'PUT' && !isBlank(providerIdentifier) ? config.endpoint__c + '/' + providerIdentifier + '?idType=providerid' : config.endpoint__c);
    req.setHeader('Authorization', 'Bearer ' + token);
    req.setHeader('apiKey', config.apiKey__c);
    req.setHeader('Content-Type', 'application/json');
    req.setHeader('x-hous-version', 'v4.0');
    req.setTimeout(30000);
    req.setBody(requestBody);

    Http http = new Http();
    HttpResponse res = http.send(req);

    Integration_Log__c log = createIntegrationLogs(methodName, requestBody, res.getBody(), 'Outbound', 'IntegrationHelper_Anywhere', res.getStatusCode() == 201 || res.getStatusCode() == 204 ? 'Success' : 'Error', String.valueOf(res.getStatusCode()), listingId);

    try {
        insert log;
    } catch (Exception e) {
        System.debug('Error inserting log: ' + e.getMessage());
    }

    return (res.getStatusCode() == 201 || res.getStatusCode() == 204);
}


    public static Wrapper_Anywhere publishListing(String listingRecordID, String action) {
        Wrapper_Anywhere result = new Wrapper_Anywhere();
        if (isBlank(listingRecordID) || isBlank(action)) {
            result.errorMsg = 'Listing ID or action is missing';
            return result;
        }

        Listing__c listing = fetchListing(listingRecordID);
        Map<String, Object> metaMappings = fetchMetaMappings(listing);
        PropertyListingWrapper_Anywhere propWrapper = buildPropertyWrapper(listing, action, metaMappings);

        result.requestBody = buildRequestBody(propWrapper);
        result.methodName = determineMethodName(action);
        result.listingType = determineListingType(listing.Listing_Type__c);
        result.providerIdentifier = listing.Broker_s_Listing_ID__c;

        return result;
    }

    public static Listing__c fetchListing(String listingId) {
        return [
            SELECT Id, Name, Listing_Type__c, Broker_s_Listing_ID__c, os_ListingPrice_pb__c, CurrencyIsoCode,
                   City_County__c, os_PostalCode_pb__c, Description__c,os_Latitude_pb__c,os_Longitude_pb__c
            FROM Listing__c
            WHERE Id = :listingId
            LIMIT 1
        ];
    }

    public static Map<String, Object> fetchMetaMappings(Listing__c listing) {
    Map<String, Object> mappings = new Map<String, Object>();

    List<Anywhere_Office_Information__mdt> officeInfoList = [
        SELECT Office_Guid__c
        FROM Anywhere_Office_Information__mdt
        WHERE Is_Active__c = true AND Currency_ISO_Code__c = :listing.CurrencyIsoCode
        LIMIT 1
    ];

    List<Country_Code_Anywhere__mdt> countryInfoList = [
        SELECT Country_Code__c, Country_Name__c
        FROM Country_Code_Anywhere__mdt
        WHERE DeveloperName = :listing.CurrencyIsoCode
        LIMIT 1
    ];

    if (!officeInfoList.isEmpty()) {
        mappings.put('OfficeInfo', officeInfoList[0]);
    }
    if (!countryInfoList.isEmpty()) {
        mappings.put('CountryInfo', countryInfoList[0]);
    }

    return mappings;
}


    public static PropertyListingWrapper_Anywhere buildPropertyWrapper(Listing__c listing, String action, Map<String, Object> metaMappings) {
    PropertyListingWrapper_Anywhere wrapper = new PropertyListingWrapper_Anywhere();
    wrapper.propertyDetails = new PropertyListingWrapper_Anywhere.cls_propertyDetails();
    wrapper.propertyDetails.propertyName = listing.Name;
    wrapper.propertyDetails.location = new PropertyListingWrapper_Anywhere.cls_location();

    if (!String.isBlank(listing.os_Latitude_pb__c)) {
        wrapper.propertyDetails.location.latitude = Double.valueOf(listing.os_Latitude_pb__c);
    }
    if (!String.isBlank(listing.os_Longitude_pb__c)) {
        wrapper.propertyDetails.location.longitude = Double.valueOf(listing.os_Longitude_pb__c);
    }

    wrapper.propertyDetails.location.city = listing.City_County__c;
    wrapper.propertyDetails.location.postalCode = listing.os_PostalCode_pb__c;

    // ✅ Added NULL CHECK for CountryInfo metadata
    if (metaMappings != null && metaMappings.containsKey('CountryInfo') && metaMappings.get('CountryInfo') != null) {
        Country_Code_Anywhere__mdt country = (Country_Code_Anywhere__mdt) metaMappings.get('CountryInfo');
        wrapper.propertyDetails.location.countryCode = country.Country_Code__c;
        wrapper.propertyDetails.location.countryName = country.Country_Name__c;
    } else {
        System.debug('CountryInfo metadata missing, skipping country assignment.');
    }

    wrapper.listPrice = listing.os_ListingPrice_pb__c;
    wrapper.currencyCode = listing.CurrencyIsoCode;
    return wrapper;
}


    public static String buildRequestBody(PropertyListingWrapper_Anywhere wrapper) {
        return JSON.serialize(wrapper);
    }

    public static String determineMethodName(String action) {
        if (action == 'Publish') return 'POST';
        if (action == 'Update' || action == 'Unpublish') return 'PUT';
        return 'POST';
    }
    public class TokenResponseAnywhere {
    
    public String token_type;
    public Integer expires_in;
    public String access_token;
    public String scope;

}

    public static String determineListingType(String listingType) {
        if (listingType == 'Sale') return 'ResidentialSale';
        if (listingType == 'Rent') return 'ResidentialRental';
        return 'Residential';
    }
}