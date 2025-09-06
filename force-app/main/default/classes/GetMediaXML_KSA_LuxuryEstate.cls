@RestResource(urlMapping='/AllMediaKSA_LuxuryEstate/') 
global class GetMediaXML_KSA_LuxuryEstate {
 @HttpGet
    global static List<Property_Media__c> getMediaForUAE() {
        try {
            // query to get Listings that have been published on KSA Website
            List<Listing__c> publishedListings = [select id, Property__c 
                                                       from Listing__c where
                                                       Publish_on_LuxuryEstate__c = true 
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
            Schema.SObjectType SObjectTypeObj = GlobalDescribeMap.get('Property_Media__c');
            Schema.DescribeSObjectResult DescribeSObjectResultObj = SObjectTypeObj.getDescribe();
            
            system.debug('====>' + DescribeSObjectResultObj.FieldSets.getMap().get('Luxury_Estate_Property_Media_XML'));
            Schema.FieldSet fieldSetObj = DescribeSObjectResultObj.FieldSets.getMap().get('Luxury_Estate_Property_Media_XML');
            
            List<Schema.FieldSetMember> fieldSetMemberList =  fieldSetObj.getFields();
            
            Set<String> setFields = new Set<String>();
            
            
            for(Schema.FieldSetMember obj:fieldSetMemberList){
                
                //  system.debug('getFieldPath = '+obj.getFieldPath());
                setFields.add(obj.getFieldPath());
            }
            system.debug('setFields = '+setFields);
            String fieldsString = String.join(new List<String>(setFields), ',');
            system.debug('fieldsString = '+fieldsString);
            String query = 'SELECT ' + fieldsString + ' FROM Property_Media__c where Property__c in :setOfPropertyIds and os_IsOnWebsite__c = true order by Sort_on_Website__c asc';
            system.debug('query = '+query);
            
            List<Property_Media__c> lstPropertyMedia = Database.query(query);
            
            if(lstPropertyMedia == null || lstPropertyMedia.isEmpty()){
                system.debug('lstPropertyMedia is empty!');
                return null; 
            }
            return lstPropertyMedia;
            
        }catch (Exception e) {
            system.debug('error msg = '+e.getMessage()+' on line = '+e.getLineNumber());
            return null; 
        }
    }
}