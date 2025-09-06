public with sharing class ListingPageController {

    public Listing__c listing { get; set; }
    public Map<Integer, Property_Media__c> mediaBySort { get; set; }
    public Boolean showImageWarning { get; set; }
    public Integer mediaCount { get; set; }

    // Boolean properties for conditional rendering
    public Boolean getHasMediaAt1() { return hasMediaAt(1); }
    public Boolean getHasMediaAt2() { return hasMediaAt(2); }
    public Boolean getHasMediaAt3() { return hasMediaAt(3); }
    public Boolean getHasMediaAt4() { return hasMediaAt(4); }
    public Boolean getHasMediaAt5() { return hasMediaAt(5); }
    public Boolean getHasMediaAt6() { return hasMediaAt(6); }
    public Boolean getHasMediaAt7() { return hasMediaAt(7); }
    public Boolean getHasMediaAt8() { return hasMediaAt(8); }

    public ListingPageController(ApexPages.StandardController stdController) {
        Id listingId = stdController.getId();
        listing = [
            SELECT Id, Name, Title_Arabic__c, gsir_property_finder_title__c, Description__c, DescriptionArabic__c,
                   Formatted_Listing_Price__c, Private_Amenities__c, QR_Code__c, Bedrooms__c, Bathrooms__c,
                   os_ListingPrice_pb__c, os_TotalArea_pb__c, Listing_Agent_Lastname__c, Listing_Agent_Email__c,
                   Listing_Agent_Info__c, Listing_Agent_Mobile_Phone__c, Listing_Agent_Firstname__c,
                   Website_Title__c, Website_Description__c
            FROM Listing__c WHERE Id = :listingId
        ];

        List<Property_Media__c> mediaList = [
            SELECT Id, Public_URL__c, Sort_on_Website__c
            FROM Property_Media__c
            WHERE Listing__c = :listing.Id
            ORDER BY Sort_on_Website__c ASC, CreatedDate ASC
        ];

        mediaBySort = new Map<Integer, Property_Media__c>();
        for (Property_Media__c media : mediaList) {
            if (media.Sort_on_Website__c != null) {
                mediaBySort.put(Integer.valueOf(media.Sort_on_Website__c), media);
            }
        }

        mediaCount = mediaBySort.size();
        showImageWarning = mediaCount < 6;
    }

    private Boolean hasMediaAt(Integer sortIndex) {
        return mediaBySort.containsKey(sortIndex);
    }

    public List<Integer> getMediaKeys() {
        return new List<Integer>(mediaBySort.keySet());
    }

    // Public getter for pdfFileName
    public String getPdfFileName() {
        String title = listing.gsir_property_finder_title__c;
        if (String.isBlank(title)) {
            return 'Listing_Brochure.pdf';
        }
        // Sanitize the title: remove invalid characters, replace spaces, and limit length
        String sanitized = title.replaceAll('[^a-zA-Z0-9\\s-]', '').replaceAll('\\s+', '_');
        // Limit filename length to avoid issues (e.g., max 100 characters)
        if (sanitized.length() > 100) {
            sanitized = sanitized.substring(0, 100);
        }
        return sanitized + '.pdf';
    }
}