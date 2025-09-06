@isTest
public class GetListingsXML_Properties_Test {

    @isTest
    public static void testProperties(){
        Property__c property = new Property__c(
        Name = 'Test Property',
        Combined_Images__c = 'photo.jpg,pexels-binyaminmellish-186077.jpg,pexels-expect-best-79873-323780.jpg,pexels-pixabay-259588.jpg',
        Floorplan_Image_URL__c = 'ahfh',
        EPC_Image_URL__c = 'vahfjl');
        insert property;
        
        Listing__c objListing = new Listing__c(
        name = 'test',
        Property__c = property.Id,
        Publish_on_KSA_Website__c = true);
        insert objListing;
        
        Test.startTest();
        GetListingsXML_Properties.getListings();
        Test.stopTest();
    }
}