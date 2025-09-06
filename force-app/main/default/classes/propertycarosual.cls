public class propertycarosual {
 @AuraEnabled(cacheable=true)
    public static List<Property_Media__c> getPropertyMedia(Id propertyId) {
        return [
            SELECT Id, Tag__c, Sort_on_Website__c, Public_URL__c
            FROM Property_Media__c
            WHERE Listing__c = :propertyId
        ];
    }
}