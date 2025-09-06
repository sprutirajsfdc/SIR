@RestResource(urlMapping='/AllListingsKSA_LuxuryEstate/*')
global class GetListingsDataXML_KSA_LuxuryEstate {

    @HttpGet
    global static List<Listing__c> getListingsForKSA_LE() {
        try {
            // Determine request type (/published or /withdrawn)
            RestRequest req = RestContext.request;
            String status = req.requestURI.toLowerCase(); // e.g. /services/apexrest/AllListingsKSA_LuxuryEstate/published

            // Get field set
            Schema.SObjectType listingType = Schema.getGlobalDescribe().get('Listing__c');
            Schema.DescribeSObjectResult describeResult = listingType.getDescribe();
            Schema.FieldSet fieldSet = describeResult.FieldSets.getMap().get('Luxury_Estate_KSA');

            List<Schema.FieldSetMember> fieldSetMembers = fieldSet.getFields();
            if (fieldSetMembers == null || fieldSetMembers.isEmpty()) {
                System.debug('Field set is empty!');
                return null;
            }

            // Prepare field names
            Set<String> fieldNames = new Set<String>();
            for (Schema.FieldSetMember member : fieldSetMembers) {
                fieldNames.add(member.getFieldPath());
            }

            // Add required fields
            fieldNames.add('Id');
            fieldNames.add('Publish_on_LuxuryEstate__c');
            fieldNames.add('Status__c');

            String fieldList = String.join(new List<String>(fieldNames), ',');

            // Handle /published
            if (status.endsWith('/published')) {
                String publishedQuery = 'SELECT ' + fieldList + ' FROM Listing__c WHERE Publish_on_LuxuryEstate__c = true';
                System.debug('Published Query: ' + publishedQuery);
                return Database.query(publishedQuery);

            // Handle /withdrawn
            } else if (status.endsWith('/withdrawn')) {
                String withdrawnQuery = 'SELECT Id, Publish_on_LuxuryEstate__c, Status__c FROM Listing__c WHERE Publish_on_LuxuryEstate__c = false AND Status__c = \'Sold\'';
                System.debug('Withdrawn Query: ' + withdrawnQuery);
                return Database.query(withdrawnQuery);
            }

            // Default empty response
            return new List<Listing__c>();

        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage() + ' on line: ' + e.getLineNumber());
            return null;
        }
    }
}