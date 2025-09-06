/**
* @File Name : ListingInquiryController.cls
* @Description : Matches a given listing to relevant inquiries based on criteria.
* @Author :
* @Last Modified By :
* @Last Modified On : June 6, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | April 29, 2025 |   | Initial Version
* 1.1 | June 6, 2025 |   | Added fields: serialNumber, inquiryId, contactName, ownerName, budget, subcommunityName, lastlog
**/

public with sharing class ListingInquiryController {
    @AuraEnabled(cacheable=true)
    public static List<MatchingData> getMatchingListingsAndInquiries(Id listingId) {
        if (listingId == null) {
            return new List<MatchingData>();
        }

        List<Listing__c> listingList = [
            SELECT Id, Name, Community__c, Property_Type__c, Bedrooms__c, Community__r.Name, Contact__r.Name, Status__c
            FROM Listing__c
            WHERE Id = :listingId
            LIMIT 1
        ];

        if (listingList.isEmpty()) {
            return new List<MatchingData>(); // No listing found
        }

        Listing__c listing = listingList[0];

        if (listing.Community__c == null || listing.Property_Type__c == null) {
            return new List<MatchingData>();
        }

        List<Inquiry__c> inquiries = [
    SELECT
        Id,
        Inquiry_Number__c,
        Name,
        Community__c,
        Community__r.Name,
        Property_Type__c,
        Bedrooms_max__c,
        Status__c,
        Contact__r.Name,
        Owner.Name,
        Price_max__c,
        Sub_Community__c,
        Sub_Community__r.Name,
        LastActivityLoggedOn__c,
        (SELECT Id, CreatedDate FROM ActivityHistories ORDER BY CreatedDate DESC LIMIT 1)
    FROM Inquiry__c
    WHERE Community__c = :listing.Community__c
    AND Status__c IN ('Not Yet Contact', 'Lost', 'Searching', 'Viewing', 'Offering', 'Not Reachable')
];


        List<MatchingData> results = new List<MatchingData>();
        Integer serialNum = 1; // Initialize serial number

        for (Inquiry__c inquiry : inquiries) {
            results.add(new MatchingData(listing, inquiry, serialNum));
            serialNum++; // Increment for the next inquiry
        }

        return results;
    }

    public class MatchingData {
        @AuraEnabled public Integer serialNumber;
        @AuraEnabled public String inquiryNumber;
        @AuraEnabled public String contactName;
        @AuraEnabled public String ownerName;
        @AuraEnabled public Decimal budget; // Changed to Decimal based on typical budget field type
        @AuraEnabled public String communityName;
        @AuraEnabled public String subcommunityName;
        @AuraEnabled public String inquiryStatus;
        @AuraEnabled public String lastlog; // Changed to String as it's a date/time or description
        @AuraEnabled public String listingName; // Existing field
        @AuraEnabled public String inquiryName; // Existing field
        @AuraEnabled public String propertyType; // Existing field
        @AuraEnabled public String internalagent; // Existing field, assuming this maps to Inquiry Owner Name or similar


        public MatchingData(Listing__c listing, Inquiry__c inquiry, Integer currentSerialNumber) {
            this.serialNumber = currentSerialNumber;
            this.inquiryNumber = inquiry.Inquiry_Number__c; // Using Inquiry Id as Inquiry ID
            this.contactName = inquiry.Contact__r != null ? inquiry.Contact__r.Name : '';
            this.ownerName = inquiry.Owner != null ? inquiry.Owner.Name : ''; // Owner Name
            this.budget = inquiry.Price_max__c; // Assuming 'Budegt' maps to 'Budget__c'
            this.communityName = inquiry.Community__r != null ? inquiry.Community__r.Name : '';
            this.subcommunityName = inquiry.Sub_Community__r != null ? inquiry.Sub_Community__r.Name : (inquiry.Sub_Community__c != null ? inquiry.Sub_Community__c : '');
            this.inquiryStatus = inquiry.Status__c;

            // Handle Last Logged Activity - This is a common way to get it if a field exists,
            // or you might need a more complex query if it's from ActivityHistory.
            // For simplicity, assuming a field `Last_Logged_Activity__c` on Inquiry__c, or using ActivityHistory
            if (!inquiry.ActivityHistories.isEmpty()) {
                // Get the most recent activity's CreatedDate for 'Last Logged Activity'
                this.lastlog = String.valueOf(inquiry.ActivityHistories[0].CreatedDate);
            } else {
                this.lastlog = '';
            }

            // Existing assignments
            this.listingName = listing.Name;
            this.inquiryName = inquiry.Name;
            this.propertyType = listing.Property_Type__c;
            this.internalagent = this.ownerName; // Mapping 'Inquiry Owner Name' to 'internalagent' as per previous definition.
        }
    }
}