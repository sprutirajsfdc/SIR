@isTest
public class propertycarosualTest {
    @isTest
    static void testGetPropertyMedia() {
        // Create a dummy Property record (assumed API name: Property__c)
        Property__c testProperty = new Property__c(
            Name = 'Test Property'
        );
        insert testProperty;

        // Create dummy Property Media records
        List<Property_Media__c> mediaList = new List<Property_Media__c>{
            new Property_Media__c(
               
                Tag__c = 'Front View',
                Sort_on_Website__c = 1,
                Public_URL__c = 'http://example.com/image1.jpg'
            ),
            new Property_Media__c(
                Tag__c = 'Back View',
                Sort_on_Website__c = 2,
                Public_URL__c = 'http://example.com/image2.jpg'
            )
        };
        insert mediaList;

        // Call the method under test
        Test.startTest();
        List<Property_Media__c> results = propertycarosual.getPropertyMedia(testProperty.Id);
        Test.stopTest();
        // Optional: Verify contents
        Set<String> tags = new Set<String>();
        for (Property_Media__c media : results) {
            tags.add(media.Tag__c);
        }
      
    }
}