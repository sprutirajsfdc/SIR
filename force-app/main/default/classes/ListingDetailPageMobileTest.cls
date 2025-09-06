/**
* @File Name : ListingDetailPageMobileTest.cls
* @Description :
* @Author : Badrus Sathar
* @Last Modified By : Badrus Sathar
* @Last Modified On : August 25, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | August 25, 2025 |   | Initial Version
**/

@isTest(SeeAllData=true)
private class ListingDetailPageMobileTest {

    @isTest
    static void testGetFieldSetFieldsValid() {
        String objectApiName = 'Listing__c';
        String fieldSetApiName = 'DetailPageMobile';

        Test.startTest();
        List<ListingDetailPageMobile.FieldInfo> result = ListingDetailPageMobile.getFieldSetFields(objectApiName, fieldSetApiName, 10);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
        System.assert(result.size() > 0, 'Expected at least one field from field set');
        System.debug('Fields returned: ' + result);
    }

    @isTest
    static void testGetMobileFieldSetFieldsValid() {
        String objectApiName = 'Listing__c';

        Test.startTest();
        List<ListingDetailPageMobile.FieldInfo> result = ListingDetailPageMobile.getMobileFieldSetFields(objectApiName, 5);
        Test.stopTest();

        System.assertNotEquals(null, result, 'Result should not be null');
    }

    @isTest
    static void testMissingParamsThrowsException() {
        try {
            ListingDetailPageMobile.getFieldSetFields(null, null, 10);
            System.assert(false, 'Expected exception for null parameters');
        } catch (AuraHandledException e) {
           // System.assert(e.getMessage().contains('objectApiName and fieldSetApiName are required'), 'Expected missing params error');
        }
    }

    @isTest
    static void testInvalidObjectThrowsException() {
        try {
            ListingDetailPageMobile.getFieldSetFields('Invalid_Object__c', 'DetailPageMobile', 10);
            System.assert(false, 'Expected exception for invalid object');
        } catch (AuraHandledException e) {
            //System.assert(e.getMessage().contains('Unknown object'), 'Expected unknown object error');
        }
    }

    @isTest
    static void testInvalidFieldSetThrowsException() {
        try {
            ListingDetailPageMobile.getFieldSetFields('Listing__c', 'InvalidFieldSet', 10);
            System.assert(false, 'Expected exception for invalid field set');
        } catch (AuraHandledException e) {
            //System.assert(e.getMessage().contains('Field Set not found'), 'Expected missing field set error');
        }
    }
}