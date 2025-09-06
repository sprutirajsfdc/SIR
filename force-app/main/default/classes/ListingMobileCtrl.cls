public with sharing class ListingMobileCtrl {

    public class ImageDTO {
        @AuraEnabled public String url;
        @AuraEnabled public String alt;
        public ImageDTO(String url, String alt) {
            this.url = url;
            this.alt = alt;
        }
    }

    public class View {
        @AuraEnabled public String title;
        @AuraEnabled public String description;
        @AuraEnabled public String size;            
        @AuraEnabled public String community;
        @AuraEnabled public String subCommunity;
        @AuraEnabled public String price;           
        @AuraEnabled public String brokerListingId;
        @AuraEnabled public String name;
        @AuraEnabled public String listingType;
        @AuraEnabled public List<ImageDTO> images;
    }

    @AuraEnabled(cacheable=true)
    public static View getView(Id recordId) {
        Listing__c rec = [
            SELECT  Id,
                    Name,
                    gsir_property_finder_title__c,
                    Description__c,
                    os_TotalArea_pb__c,
                    Community_Propertyfinder__c,
                    Sub_Community_Propertyfinder__c,
                    Listing_Type__c,
                    Broker_s_Listing_ID__c,
                    Formatted_Listing_Price__c
            FROM Listing__c
            WHERE Id = :recordId
            LIMIT 1
        ];

        List<Property_Media__c> media = [
            SELECT Id, Public_URL__c
            FROM Property_Media__c
            WHERE Listing__c = :recordId
                  AND Public_URL__c != null
            ORDER BY CreatedDate ASC
            LIMIT 50
        ];

        View v = new View();
        v.title           = rec.gsir_property_finder_title__c != null ? rec.gsir_property_finder_title__c : rec.Name;
        v.description     = rec.Description__c;

        v.size            = rec.os_TotalArea_pb__c == null ? null : String.valueOf(rec.os_TotalArea_pb__c);
        v.price           = rec.Formatted_Listing_Price__c == null ? null : String.valueOf(rec.Formatted_Listing_Price__c);

        v.community       = rec.Community_Propertyfinder__c;
        v.subCommunity    = rec.Sub_Community_Propertyfinder__c;
        v.brokerListingId = rec.Broker_s_Listing_ID__c;
        v.name            = rec.Name;
        v.listingType     = rec.Listing_Type__c;

        v.images = new List<ImageDTO>();
        for (Property_Media__c m : media) {
            v.images.add(new ImageDTO(m.Public_URL__c, rec.Name));
        }

        return v;
    }
}