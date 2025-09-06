trigger PropertyMediaTrigger on Property_Media__c (after insert, after update, after delete) {
    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)) {
        PropertyMediaHandler.updateListingWithMediaUrls(Trigger.new);
    }
    
    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)) {
        
        system.debug('inside PropertyMediaTrigger!');
        
        Map<Id, Property_Media__c> oldMapMedia = Trigger.oldMap;
        
		Set<String> setPropertyIds = new Set<String>();
            
            for(Property_Media__c objMedia : trigger.new){
                
                    setPropertyIds.add(objMedia.Property__c);
               
            }
            
            if(setPropertyIds.isEmpty()){
                system.debug('no properties with media!');
                return;
            }
            
            Property_CombineImages.combineImagesOnInsert(setPropertyIds);
    }
    
    if (Trigger.isAfter && Trigger.isDelete){
        
        system.debug('in after delete!');
        
        Set<String> setPropertyIds = new Set<String>();

        List<Property_Media__c> deletedMedia = Trigger.old;
		
        for(Property_Media__c objMedia : deletedMedia){
                
         setPropertyIds.add(objMedia.Property__c);
               
        }
            
            if(setPropertyIds.isEmpty()){
                system.debug('no properties with media!');
                return;
            }
            
            Property_CombineImages.combineImagesOnInsert(setPropertyIds);
        
        
    }
    
}