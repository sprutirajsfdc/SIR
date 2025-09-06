@RestResource(urlMapping='/AllListingsKSA/*')
global class GetListingsDataXML_KSA {

    @HttpGet
    global static List<Listing__c> getListingsForKSA() {
        RestRequest req = RestContext.request;
        String status = req.requestURI.toLowerCase(); // e.g., /services/apexrest/AllListingsKSA/published

        // Get field set
        Schema.SObjectType listingType = Schema.getGlobalDescribe().get('Listing__c');
        Schema.DescribeSObjectResult describeResult = listingType.getDescribe();
        Schema.FieldSet fieldSet = describeResult.FieldSets.getMap().get('KSA_Website');
        List<Schema.FieldSetMember> fieldSetMembers = fieldSet.getFields();

        Set<String> fieldNames = new Set<String>();
        for (Schema.FieldSetMember member : fieldSetMembers) {
            fieldNames.add(member.getFieldPath());
        }

        fieldNames.add('Id');
        fieldNames.add('Publish_on_KSA_Website__c');
        fieldNames.add('Status__c');

        String fieldList = String.join(new List<String>(fieldNames), ',');

        // Return different lists based on URL path
        if (status.endsWith('/published')) {
            String query = 'SELECT ' + fieldList + ' FROM Listing__c WHERE Publish_on_KSA_Website__c = true';
            return Database.query(query);

        } else if (status.endsWith('/withdrawn')) {
            // Only return Ids for withdrawn, plus fields for test assertions
            return [SELECT Id, Publish_on_KSA_Website__c, Status__c FROM Listing__c WHERE Publish_on_KSA_Website__c = false AND Status__c = 'Sold'];
        }

        return new List<Listing__c>();
    }
}