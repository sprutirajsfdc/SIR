@isTest
private class Wrapper_AnywhereTest {

    @isTest
    static void testWrapperUsage() {
        // 1. Create instance
        Wrapper_Anywhere wrapper = new Wrapper_Anywhere();

        // 2. Assign test data
        wrapper.methodName = 'POST';
        wrapper.requestBody = '{"sample":"data"}';
        wrapper.listingType = 'ResidentialSale';
        wrapper.providerIdentifier = '1234567890';
        wrapper.errorMsg = 'Some error occurred';

        // 3. Serialize to JSON
        String jsonString = JSON.serialize(wrapper);
        System.assertNotEquals(null, jsonString, 'Serialization failed');

        // 4. Deserialize back (optional)
        Wrapper_Anywhere parsedWrapper = (Wrapper_Anywhere) JSON.deserialize(jsonString, Wrapper_Anywhere.class);
        System.assertEquals('POST', parsedWrapper.methodName);
        System.assertEquals('ResidentialSale', parsedWrapper.listingType);
    }
}