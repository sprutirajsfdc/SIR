@istest
public class Property_CombineImages_Test {

    @istest
    public static void test1(){
        
        List<Property_Media__c> lstPropMedia = new List<Property_Media__c>();
        
        //create media
        Property__c property = new Property__c(
        Name = 'Test Property',
        Combined_Images__c = 'photo.jpg,pexels-binyaminmellish-186077.jpg,pexels-expect-best-79873-323780.jpg,pexels-pixabay-259588.jpg',
        Floorplan_Image_URL__c = 'ahfh',
        EPC_Image_URL__c = 'vahfjl');
        insert property;
        
        // Create Property Media records linked to the above properties
        Property_Media__c media1 = new Property_Media__c(
            Property__c = property.Id,
            Sort_on_Website__c = 1,
            Public_URL__c = 'sbvj'
         );
        lstPropMedia.add(media1);
        Property_Media__c media2 = new Property_Media__c(
            Property__c = property.Id,
            Sort_on_Website__c = 2,
            Public_URL__c = 'nhjkm'
         );
        lstPropMedia.add(media2);
        
        Test.startTest();
       // insert media1;
        insert lstPropMedia;
        delete lstPropMedia[0];
        Test.stopTest();
        /*
        
        insert new List<Property_Media__c>{media1, media2};
        */    
    }
}