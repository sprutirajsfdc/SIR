@RestResource(urlMapping='/AllListings_AbuDhabiSIR/*')
global class GetListingsDataXML_AbuDhabiSIR {

    @HttpGet
    global static List<Listing__c> getListingsForAbuDhabiSIR() {
        try {
            // Determine request path
            RestRequest req = RestContext.request;
            String status = req.requestURI.toLowerCase();

            // Get field set
            Schema.SObjectType listingType = Schema.getGlobalDescribe().get('Listing__c');
            Schema.DescribeSObjectResult describeResult = listingType.getDescribe();
            Schema.FieldSet fieldSet = describeResult.FieldSets.getMap().get('Abudabi_XML_feed_Listing_fields');
            List<Schema.FieldSetMember> fieldSetMembers = fieldSet.getFields();

            if (fieldSetMembers == null || fieldSetMembers.isEmpty()) {
                System.debug('Field set is empty!');
                return null;
            }

            Set<String> fieldNames = new Set<String>();
            for (Schema.FieldSetMember member : fieldSetMembers) {
                fieldNames.add(member.getFieldPath());
            }

            // Include necessary fields
            fieldNames.add('Id');
            fieldNames.add('Publish_on_Abu_Dhabi_SIR_Website__c');
            fieldNames.add('Published_Date_Abu_Dhabi_SIR_Website__c');
            fieldNames.add('Status__c');
            fieldNames.add('CurrencyIsoCode');

            String fieldList = String.join(new List<String>(fieldNames), ',');

            // Published listings (only in USD)
            if (status.endsWith('/published')) {
                String query = 'SELECT ' + fieldList +
                               ' FROM Listing__c ' +
                               'WHERE Publish_on_Abu_Dhabi_SIR_Website__c = true ' +
                               'AND CurrencyIsoCode = \'USD\'';
                System.debug('Published Query: ' + query);
                return Database.query(query);

            // Withdrawn listings (only in USD)
            } else if (status.endsWith('/withdrawn')) {
                String withdrawnQuery = 'SELECT Id, Publish_on_Abu_Dhabi_SIR_Website__c, Status__c, CurrencyIsoCode ' +
                                        'FROM Listing__c ' +
                                        'WHERE Publish_on_Abu_Dhabi_SIR_Website__c = false ' +
                                        'AND Status__c = \'Sold\' ' +
                                        'AND CurrencyIsoCode = \'USD\'';
                System.debug('Withdrawn Query: ' + withdrawnQuery);
                return Database.query(withdrawnQuery);
            }

            // If URL path doesn't match
            return new List<Listing__c>();

        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage() + ' at line ' + e.getLineNumber());
            return null;
        }
    }
}