public class Property_CombineImages {
    
    public static void combineImagesOnInsert(Set<String> setProptyIds){
        system.debug('inside combineImagesOnInsert!');
        String extractAfterImgURL = Label.extractAfter_ImgURL;
        
        //query & fetch propty recs
        List<Property__c> lstProperties = [select id, Combined_Images__c
                                           from Property__c 
                                           where id in:setProptyIds];
        
        //query & fetch propty media
        List<Property_Media__c> lstMedia = [select id, Public_URL__c, Property__c, Sort_on_Website__c 
                                            from Property_Media__c 
                                            where Property__c in:setProptyIds
                                            and (Tag__c != 'EPC' and Tag__c != 'Floorplan') 
                                            and (Sort_on_Website__c != null)
                                            and Public_URL__c != null
                                            order by Sort_on_Website__c asc];
        
        for(Property__c objPropty:lstProperties){
            objPropty.Combined_Images__c = '';
            for(Property_Media__c objPropMed:lstMedia){
                if(objPropty.Id == objPropMed.Property__c){
                    String extractedPath = objPropMed.Public_URL__c.substringAfter(extractAfterImgURL);
                    objPropty.Combined_Images__c = objPropty.Combined_Images__c + ','+extractedPath;
                } 
            }
            objPropty.Combined_Images__c = objPropty.Combined_Images__c.replaceFirst(',', '');
            system.debug('objPropty.Combined_Images__c = '+objPropty.Combined_Images__c);
        }
        
        try{
            update lstProperties;
            system.debug('updated!');
        }catch(Exception e){
            system.debug('error : '+e.getMessage()+' on line : '+e.getLineNumber());
        }
        
    }
}