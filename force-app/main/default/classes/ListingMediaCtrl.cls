/**
* @File Name : ListingMediaCtrl .cls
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

public with sharing class ListingMediaCtrl {

    public class MediaInfo {
        @AuraEnabled public String id;
        @AuraEnabled public String title;
        @AuraEnabled public String url;      
        @AuraEnabled public String thumbUrl;  
    }

    @AuraEnabled(cacheable=true)
    public static List<MediaInfo> getMedia(Id recordId) {
        if (recordId == null) return new List<MediaInfo>();

        List<Property_Media__c> rows = [
            SELECT Id, Name, Public_URL__c
            FROM Property_Media__c
            WHERE Listing__c = :recordId
              AND Public_URL__c != null
            ORDER BY CreatedDate ASC
            LIMIT 500
        ];

        Set<String> seen = new Set<String>();
        List<MediaInfo> out = new List<MediaInfo>();
        for (Property_Media__c r : rows) {
            if (String.isBlank(r.Public_URL__c)) continue;
            String u = r.Public_URL__c.trim();
            if (seen.contains(u)) continue;
            seen.add(u);

            MediaInfo m = new MediaInfo();
            m.id = (String) r.Id;
            m.title = r.Name;
            m.url = u;
            m.thumbUrl = u; 
            out.add(m);
        }
        return out;
    }
}