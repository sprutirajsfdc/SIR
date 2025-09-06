@RestResource(urlMapping='/AllPropertiesKSA/') 
global class GetListingsXML_Properties {
    
    @HttpGet
    global static List<Property__c> getListings() {
        try {
            // query to get Listings that have been published on KSA Website
            List<Listing__c> publishedListings = [select id, Property__c 
                                                  from Listing__c
                                                  where Publish_on_KSA_Website__c = true
                                                 ];
            
            if(publishedListings == null || publishedListings.size() <= 0){
                system.debug('there r no publishedListings, no media to display!');
                return null;
            }
            
            Set<String> setOfPropertyIds = new Set<String>();
            
            for(Listing__c objListing : publishedListings){
                if(String.isNotBlank(objListing.Property__c)){
                    setOfPropertyIds.add(objListing.Property__c); 
                }
                
            }
            system.debug('setOfPropertyIds = '+setOfPropertyIds);
            
            if(setOfPropertyIds == null || setOfPropertyIds.size() <= 0){
                system.debug('there r no setOfPropertyIds, no media to display!');
                return null;
            }
            
            Map<String, Schema.SObjectType> GlobalDescribeMap = Schema.getGlobalDescribe(); 
            Schema.SObjectType SObjectTypeObj = GlobalDescribeMap.get('Property__c');
            Schema.DescribeSObjectResult DescribeSObjectResultObj = SObjectTypeObj.getDescribe();
            
            system.debug('====>' + DescribeSObjectResultObj.FieldSets.getMap().get('XML_feed_Property_fields'));
            Schema.FieldSet fieldSetObj = DescribeSObjectResultObj.FieldSets.getMap().get('XML_feed_Property_fields');
            
            List<Schema.FieldSetMember> fieldSetMemberList =  fieldSetObj.getFields();
            
            Set<String> setFields = new Set<String>();
            
            
            for(Schema.FieldSetMember obj:fieldSetMemberList){
                
                setFields.add(obj.getFieldPath());
            }
            system.debug('setFields = '+setFields);
            String fieldsString = String.join(new List<String>(setFields), ',');
            system.debug('fieldsString = '+fieldsString);
            String query = 'SELECT ' + fieldsString + ' FROM Property__c where id in :setOfPropertyIds';
            system.debug('query = '+query);
            
            List<Property__c> lstProperties = Database.query(query);
            
            if(lstProperties == null || lstProperties.isEmpty()){
                system.debug('lstProperties is empty!');
                return null; 
            }
            return lstProperties;
            
        }catch (Exception e) {
            system.debug('error msg = '+e.getMessage()+' on line = '+e.getLineNumber());
            return null; 
        }
    }
    
}