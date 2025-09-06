/**
* @File Name : similarListingsCityController.cls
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

public with sharing class SimilarListingsCityController {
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
    public static List<ListingTile> getSimilarByCity(Id listingId) {
        List<ListingTile> out = new List<ListingTile>();
        if (listingId == null) return out;

        Listing__c cur = [
            SELECT Id, City__c
            FROM Listing__c
            WHERE Id = :listingId
            LIMIT 1
        ];
        if (String.isBlank(cur.City__c)) return out;

        String pattern = '%' + cur.City__c + '%';

        List<Property_Media__c> rows = [
            SELECT Id, Public_URL__c, Listing__c,
                   Listing__r.Id, Listing__r.Name,
                   Listing__r.Auto_Generated_broker_reference_ID__c,
                   Listing__r.Listing_Type__c,
                   Listing__r.Community__c,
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
                    AND City__c LIKE :pattern
              )
            ORDER BY CreatedDate DESC
            LIMIT 300
        ];

        Set<Id> seen = new Set<Id>();
        for (Property_Media__c m : rows) {
            if (m.Listing__c == null || m.Listing__r == null || seen.contains(m.Listing__c)) continue;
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
            seen.add(m.Listing__c);
            if (out.size() >= 12) break;
        }
        return out;
    }
}