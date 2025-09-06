@RestResource(urlMapping='/AllListingsKSA_JamesEdition/*')
global class GetListingsDataXML_KSA_JamesEdition {

    @HttpGet
    global static List<Listing__c> getListingsForKSA_JE() {
        try {
            // Get request path to determine whether it's /published or /withdrawn
            RestRequest req = RestContext.request;
            String status = req.requestURI.toLowerCase(); 

            // Get field set
            Schema.SObjectType listingType = Schema.getGlobalDescribe().get('Listing__c');
            Schema.DescribeSObjectResult describeResult = listingType.getDescribe();
            Schema.FieldSet fieldSet = describeResult.FieldSets.getMap().get('James_Edition_XML_feed_Listing_fields');
            List<Schema.FieldSetMember> fieldSetMembers = fieldSet.getFields();

            if (fieldSetMembers == null || fieldSetMembers.isEmpty()) {
                System.debug('Field set is empty!');
                return null;
            }

            Set<String> fieldNames = new Set<String>();
            for (Schema.FieldSetMember member : fieldSetMembers) {
                fieldNames.add(member.getFieldPath());
            }

            // Always include necessary fields used in logic or test assertions
            fieldNames.add('Id');
            fieldNames.add('Publish_on_James_Edition__c');
            fieldNames.add('Status__c');

            String fieldList = String.join(new List<String>(fieldNames), ',');

            // ✅ Return different lists based on URL path
            if (status.endsWith('/published')) {
                String query = 'SELECT ' + fieldList + ' FROM Listing__c WHERE Publish_on_James_Edition__c = true';
                System.debug('Published Query: ' + query);
                return Database.query(query);

            } else if (status.endsWith('/withdrawn')) {
                String withdrawnQuery = 'SELECT Id, Publish_on_James_Edition__c, Status__c FROM Listing__c WHERE Publish_on_James_Edition__c = false AND Status__c = \'Sold\'';
                System.debug('Withdrawn Query: ' + withdrawnQuery);
                return Database.query(withdrawnQuery);
            }

            // Default: return empty list if path not matched
            return new List<Listing__c>();
        } catch (Exception e) {
            System.debug('error msg = ' + e.getMessage() + ' on line = ' + e.getLineNumber());
            return null;
        }
    }
}