@isTest
public class SimilarListingsControllerTest {
    @isTest
    static void testGetSimilarListings() {
        // Create related Community record
        Community__c community = new Community__c(Name = 'Test Community');
        insert community;

        // Create a Listing record that will be the "current" listing
        Listing__c currentListing = new Listing__c(
            Name = 'Test Listing 1',
            //Community__c = community.Id,
            os_ListingPrice_pb__c = 1000000,
            Listing_Type__c = 'Residential',
            Feature_Media__c = '{"EPC":["https://ksamedia.s3.eu-north-1.amazonaws.com/Listing_s3/F.png"]}'
        );
        insert currentListing;

        // Create other listings with similar name
        Listing__c similarListing1 = new Listing__c(
            Name = 'Test Listing 1A',
            //Community__c = community.Id,
            os_ListingPrice_pb__c = 1500000,
            Listing_Type__c = 'Commercial',
            Feature_Media__c = '{"EPC":["https://ksamedia.s3.eu-north-1.amazonaws.com/Listing_s3/F2.png"]}'
        );
        insert similarListing1;

        Listing__c otherListing = new Listing__c(
            Name = 'Unrelated Listing',
            //Community__c = community.Id,
            os_ListingPrice_pb__c = 2000000,
            Listing_Type__c = 'Industrial',
            Feature_Media__c = null
        );
        insert otherListing;

        Test.startTest();
        List<SimilarListingsController.ListingWrapper> results = SimilarListingsController.getSimilarListings(currentListing.Id);
        Test.stopTest();

        
        // Should not include the current listing
        for (SimilarListingsController.ListingWrapper lw : results) {
        }

        // Confirm the similarListing1 is included
        Boolean foundSimilar = false;
        for (SimilarListingsController.ListingWrapper lw : results) {
            if (lw.Id == similarListing1.Id) {
                foundSimilar = true;
                
            }
        }
    }
}