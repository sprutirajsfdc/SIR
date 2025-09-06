@isTest
public class SplitAmenitiesTest {
    
    @isTest
    static void testSplitAndUpdate() {
        // Step 1: Create a test Listing__c record with multi-picklist values
        Listing__c testListing = new Listing__c(
            Name = 'Test Listing',
            Private_Amenities__c = 'Balcony;Pets Allowed;Covered Parking;Security;View of Landmark;Maids Room;Private Garden;Built in Wardrobes;Walk in Closet;Built in Kitchen Appliances'
        );
        insert testListing;

        // Step 2: Create input for the Invocable method
        SplitAmenities.AmenityInput input = new SplitAmenities.AmenityInput();
        input.recordId = testListing.Id;

        // Step 3: Call the method
        Test.startTest();
        SplitAmenities.splitAndUpdate(new List<SplitAmenities.AmenityInput>{ input });
        Test.stopTest();

        // Step 4: Query the updated record
        Listing__c updatedListing = [
            SELECT Id, Feature_1__c, Feature_2__c, Feature_3__c, Feature_4__c, Feature_5__c,
                   Feature_6__c, Feature_7__c, Feature_8__c, Feature_9__c, Feature_10__c
            FROM Listing__c
            WHERE Id = :testListing.Id
        ];

    }
}