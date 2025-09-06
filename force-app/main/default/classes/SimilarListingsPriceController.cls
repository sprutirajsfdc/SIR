/**
* @File Name : similarListingsPriceController.cls
* @Description :
* @Author : Badrus Sathar
* @Last Modified By : Badrus Sathar
* @Last Modified On : August 24, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 24, 2025 |   | Initial Version
**/

public with sharing class SimilarListingsPriceController {

    public class ListingTile {
        @AuraEnabled public Id Id;
        @AuraEnabled public String Name;
        @AuraEnabled public String listingType;
        @AuraEnabled public String autoId;
        @AuraEnabled public String CommunityName;
        @AuraEnabled public String City;
        @AuraEnabled public Decimal ListingPrice;
        @AuraEnabled public String ThumbnailUrl;
        @AuraEnabled public Integer Bedrooms;
        @AuraEnabled public Integer Bathrooms;
    }

    @AuraEnabled(cacheable=true)
    public static List<ListingTile> getSimilarByPrice(Id listingId) {
        List<ListingTile> out = new List<ListingTile>();
        if (listingId == null) return out;
        Listing__c cur = [
            SELECT Id, Formatted_Listing_Price__c, os_ListingPrice_pb__c
            FROM Listing__c
            WHERE Id = :listingId
            LIMIT 1
        ];

        Decimal basePrice = (cur.Formatted_Listing_Price__c != null)
            ? cur.Formatted_Listing_Price__c
            : cur.os_ListingPrice_pb__c;

        if (basePrice == null) return out;

        // ±20% range
        Decimal low  = (basePrice * 80) / 100;
        Decimal high = (basePrice * 120) / 100;

        List<Property_Media__c> rows = [
            SELECT Id, Public_URL__c, Listing__c,
                   Listing__r.Id, Listing__r.Name,
                   Listing__r.Auto_Generated_broker_reference_ID__c,
                   Listing__r.Listing_Type__c,
                   Listing__r.Community__r.Name,
                   Listing__r.City__c,
                   Listing__r.os_ListingPrice_pb__c,
                   Listing__r.Bedrooms__c, Listing__r.Bathrooms__c
            FROM Property_Media__c
            WHERE Public_URL__c != null
              AND Listing__c IN (
                  SELECT Id
                  FROM Listing__c
                  WHERE Id != :listingId
                    AND os_ListingPrice_pb__c != null
                    AND os_ListingPrice_pb__c >= :low
                    AND os_ListingPrice_pb__c <= :high
              )
            ORDER BY CreatedDate DESC
            LIMIT 300
        ];

        Set<Id> seenListing = new Set<Id>();
        for (Property_Media__c m : rows) {
            Id lid = m.Listing__c;
            if (lid == null || seenListing.contains(lid) || m.Listing__r == null) continue;

            ListingTile t = new ListingTile();
            t.Id            = m.Listing__r.Id;
            t.Name          = m.Listing__r.Name;
            t.autoId        = m.Listing__r.Auto_Generated_broker_reference_ID__c;
            t.listingType   = m.Listing__r.Listing_Type__c;
            t.CommunityName = (m.Listing__r.Community__r != null) ? m.Listing__r.Community__r.Name : null;
            t.City          = m.Listing__r.City__c;
            t.ListingPrice  = m.Listing__r.os_ListingPrice_pb__c;
            t.Bedrooms      = (m.Listing__r.Bedrooms__c  == null) ? null : m.Listing__r.Bedrooms__c.intValue();
            t.Bathrooms     = (m.Listing__r.Bathrooms__c == null) ? null : m.Listing__r.Bathrooms__c.intValue();
            t.ThumbnailUrl  = String.isNotBlank(m.Public_URL__c) ? m.Public_URL__c : '/resource/default_thumbnail';

            out.add(t);
            seenListing.add(lid);
            if (out.size() >= 12) break;
        }

        return out;
    }
}