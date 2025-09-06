public class SplitAmenities {

    public class AmenityInput {
        @InvocableVariable(required=true)
        public Id recordId;
    }

    @InvocableMethod(label='Split Amenities and Update Feature Fields')
    public static void splitAndUpdate(List<AmenityInput> inputs) {
        List<Listing__c> listingsToUpdate = new List<Listing__c>();

        for (AmenityInput input : inputs) {
            Listing__c listing = [SELECT Id, Private_Amenities__c FROM Listing__c WHERE Id = :input.recordId LIMIT 1];

            if (String.isNotBlank(listing.Private_Amenities__c)) {
                List<String> amenities = listing.Private_Amenities__c.split(';');

                // Create new instance to update
                Listing__c updateListing = new Listing__c(Id = listing.Id);

                for (Integer i = 0; i < amenities.size() && i < 10; i++) {
                    String featureField = 'Feature_' + String.valueOf(i + 1) + '__c';
                    updateListing.put(featureField, amenities[i].trim());
                }

                listingsToUpdate.add(updateListing);
            }
        }

        if (!listingsToUpdate.isEmpty()) {
            update listingsToUpdate;
        }
    }
}