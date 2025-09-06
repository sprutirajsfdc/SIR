public class InquiryMatchController {

    @AuraEnabled
    public static List<ListingWrapper> getFilteredListings(Id inquiryId) {
        // Fetch the Inquiry and its related Listing
        Inquiry__c inquiry = [
            SELECT Size_min__c, Bedrooms_min__c, Bathrooms_min__c, Initial_Inquiry_Listing__c,
                   Initial_Inquiry_Listing__r.Id, Initial_Inquiry_Listing__r.Name, Initial_Inquiry_Listing__r.Listing_Address__c,
                   Initial_Inquiry_Listing__r.os_ListingPrice_pb__c, Initial_Inquiry_Listing__r.Bedrooms__c,
                   Initial_Inquiry_Listing__r.Bathrooms__c, Initial_Inquiry_Listing__r.os_TotalArea_pb__c,
                   Initial_Inquiry_Listing__r.Status__c
            FROM Inquiry__c
            WHERE Id = :inquiryId
        ];

        // If Inquiry is not linked to any Listing, return empty
        if (inquiry.Initial_Inquiry_Listing__c == null) {
            return new List<ListingWrapper>();
        }

        // Extract Inquiry filter criteria
        Integer sizeMin     = inquiry.Size_min__c != null ? Integer.valueOf(inquiry.Size_min__c) : 0;
        Integer bedroomMin  = inquiry.Bedrooms_min__c != null ? Integer.valueOf(inquiry.Bedrooms_min__c) : 0;
        Integer bathroomMin = inquiry.Bathrooms_min__c != null ? Integer.valueOf(inquiry.Bathrooms_min__c) : 0;

        Listing__c listing = inquiry.Initial_Inquiry_Listing__r;

        // Match Listing to Inquiry filters
        Boolean isMatch = (
            listing.Bedrooms__c == bedroomMin &&
            listing.Bathrooms__c == bathroomMin &&
            listing.os_TotalArea_pb__c != null &&
            listing.os_TotalArea_pb__c >= sizeMin
        );

        if (!isMatch) {
            return new List<ListingWrapper>();
        }

        // Try to fetch a thumbnail image if available
        String thumbnailUrl = null;
        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId
            FROM ContentDocumentLink
            WHERE LinkedEntityId = :listing.Id
            LIMIT 1
        ];

        if (!links.isEmpty()) {
            List<ContentVersion> versions = [
                SELECT Id
                FROM ContentVersion
                WHERE ContentDocumentId = :links[0].ContentDocumentId
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
            if (!versions.isEmpty()) {
                thumbnailUrl = '/sfc/servlet.shepherd/version/download/' + versions[0].Id;
            }
        }

        // Wrap and return the matched listing
        return new List<ListingWrapper>{
            new ListingWrapper(listing, thumbnailUrl)
        };
    }

    // Wrapper class for the frontend (e.g. LWC)
    public class ListingWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String title;
        @AuraEnabled public String address;
        @AuraEnabled public Decimal price;
        @AuraEnabled public Integer bedrooms;
        @AuraEnabled public Integer bathrooms;
        @AuraEnabled public String status;
        @AuraEnabled public String thumbnailUrl;

        public ListingWrapper(Listing__c listing, String thumbnail) {
            id = listing.Id;
            title = listing.Name;
            address = listing.Listing_Address__c;
            price = listing.os_ListingPrice_pb__c;
            bedrooms = listing.Bedrooms__c != null ? Integer.valueOf(listing.Bedrooms__c) : 0;
            bathrooms = listing.Bathrooms__c != null ? Integer.valueOf(listing.Bathrooms__c) : 0;
            status = listing.Status__c;
            thumbnailUrl = thumbnail;
        }
    }
}