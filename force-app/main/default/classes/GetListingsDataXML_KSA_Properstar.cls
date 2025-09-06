@RestResource(urlMapping='/AllListingsKSA_Properstar/*')
global class GetListingsDataXML_KSA_Properstar {

    @HttpGet
    global static List<Listing__c> getListingsForProperstar() {
        try {
            RestRequest req = RestContext.request;
            String status = req.requestURI.toLowerCase();

            // Get FieldSet for Properstar
            Schema.SObjectType sObjType = Schema.getGlobalDescribe().get('Listing__c');
            Schema.DescribeSObjectResult sObjDescribe = sObjType.getDescribe();
            Schema.FieldSet fieldSetObj = sObjDescribe.FieldSets.getMap().get('Properstar_KSA');
            List<Schema.FieldSetMember> fieldSetMembers = fieldSetObj.getFields();

            if (fieldSetMembers == null || fieldSetMembers.isEmpty()) {
                System.debug('Field set is empty!');
                return null;
            }

            Set<String> fieldNames = new Set<String>();
            for (Schema.FieldSetMember f : fieldSetMembers) {
                fieldNames.add(f.getFieldPath());
            }

            // Add essential fields
            fieldNames.add('Id');
            fieldNames.add('Published_On_Properstar__c');
            fieldNames.add('Status__c');

            String fieldList = String.join(new List<String>(fieldNames), ',');

            // Handle /published
            if (status.endsWith('/published')) {
                String publishedQuery = 'SELECT ' + fieldList + ' FROM Listing__c WHERE Published_On_Properstar__c = true';
                System.debug('Published Query: ' + publishedQuery);
                return Database.query(publishedQuery);

            // Handle /withdrawn
            } else if (status.endsWith('/withdrawn')) {
                String withdrawnQuery = 'SELECT Id, Published_On_Properstar__c, Status__c FROM Listing__c WHERE Published_On_Properstar__c = false AND Status__c = \'Sold\'';
                System.debug('Withdrawn Query: ' + withdrawnQuery);
                return Database.query(withdrawnQuery);
            }

            // Default: return empty list if path not matched
            return new List<Listing__c>();
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage() + ' on line: ' + e.getLineNumber());
            return null;
        }
    }
}