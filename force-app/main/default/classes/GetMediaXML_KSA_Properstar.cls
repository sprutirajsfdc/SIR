@RestResource(urlMapping='/AllMediaKSA_Properstar/')
global class GetMediaXML_KSA_Properstar {

    @HttpGet
    global static List<Property_Media__c> getMediaForKSA() {
        try {
            List<Listing__c> publishedListings = [
                SELECT Id, Property__c 
                FROM Listing__c 
                WHERE Published_On_Properstar__c = true
            ];

            if (publishedListings.isEmpty()) {
                System.debug('No published listings found.');
                return null;
            }

            Set<Id> propertyIds = new Set<Id>();
            for (Listing__c listing : publishedListings) {
                if (String.isNotBlank(listing.Property__c)) {
                    propertyIds.add(listing.Property__c);
                }
            }

            if (propertyIds.isEmpty()) {
                System.debug('No valid property IDs found.');
                return null;
            }

            Schema.DescribeSObjectResult describeResult = Property_Media__c.SObjectType.getDescribe();
            Schema.FieldSet fieldSet = describeResult.FieldSets.getMap().get('Properstar_Property_Media_XML');

            Set<String> fieldPaths = new Set<String>();

            if (fieldSet != null) {
                for (Schema.FieldSetMember member : fieldSet.getFields()) {
                    fieldPaths.add(member.getFieldPath());
                }
            }

            // Fallback: if field set missing or empty, use a fixed set of fields
            if (fieldPaths.isEmpty()) {
                fieldPaths.add('Id');
                fieldPaths.add('Name');
                fieldPaths.add('Property__c');
                fieldPaths.add('os_IsOnWebsite__c');
                fieldPaths.add('Sort_on_Website__c');
            }

            String query = 'SELECT ' + String.join(fieldPaths, ',') +
                           ' FROM Property_Media__c' +
                           ' WHERE Property__c IN :propertyIds' +
                           ' AND os_IsOnWebsite__c = true' +
                           ' ORDER BY Sort_on_Website__c ASC';

            List<Property_Media__c> mediaList = Database.query(query);

            if (mediaList.isEmpty()) {
                System.debug('No media found for the given properties.');
                return null;
            }

            return mediaList;

        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage() + ' at line ' + e.getLineNumber());
            return null;
        }
    }
}