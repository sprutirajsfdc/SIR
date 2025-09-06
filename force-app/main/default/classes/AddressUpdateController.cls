public with sharing class AddressUpdateController {
    @AuraEnabled
    public static void updateAddressFields(
        Id recordId,
        String city,
        String state,
        String street,
        String postalCode,
        String country
    ) {
        if (recordId == null) {
            throw new AuraHandledException('Missing record ID');
        }

        // Combine full address for geocoding
        String fullAddress = street + ', ' + city + ', ' + state + ', ' + postalCode + ', ' + country;
        String encodedAddress = EncodingUtil.urlEncode(fullAddress, 'UTF-8');

        // Get API key from Custom Metadata
        String apiKey = [SELECT API_Key__c FROM GoogleMapsConfig__mdt WHERE DeveloperName = 'GoogleMaps' LIMIT 1].API_Key__c;

        // Call Google Geocoding API
        String url = 'https://maps.googleapis.com/maps/api/geocode/json?address=' + encodedAddress + '&key=' + apiKey;
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(url);
        req.setMethod('GET');
        req.setTimeout(10000);

        HttpResponse res = http.send(req);
        if (res.getStatusCode() != 200) {
            throw new AuraHandledException('Geocoding failed: ' + res.getStatus());
        }

        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
        if ((String) result.get('status') != 'OK') {
            throw new AuraHandledException('Google API error: ' + result.get('status'));
        }

        Map<String, Object> geometry = (Map<String, Object>) ((Map<String, Object>) ((List<Object>) result.get('results'))[0]).get('geometry');
        Map<String, Object> location = (Map<String, Object>) geometry.get('location');

        String latitude = String.valueOf(String.valueOf(location.get('lat')));
        String longitude = String.valueOf(String.valueOf(location.get('lng')));

        // Update record
        Listing__c listing = [SELECT Id FROM Listing__c WHERE Id = :recordId LIMIT 1];
        listing.City__c = city;
        listing.os_State_pb__c = state;
        listing.os_Street_pb__c = street;
        listing.os_PostalCode_pb__c = postalCode;
        listing.Country__c = country;
        listing.Address__c = fullAddress;
        listing.os_Latitude_pb__c = latitude;
        listing.os_Longitude_pb__c = longitude;

        update listing;
    }
}