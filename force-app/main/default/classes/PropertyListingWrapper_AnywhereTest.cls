@isTest
private class PropertyListingWrapper_AnywhereTest {

    @isTest
    static void testWrapperSerialization() {
        // Create and populate the main wrapper
        PropertyListingWrapper_Anywhere wrapper = new PropertyListingWrapper_Anywhere();
        wrapper.expiresOn = '2025-12-31T23:59:59Z';
        wrapper.primaryMLS = 'ABC123';
        wrapper.rent = 1500.00;
        wrapper.rentalFrequencyDescription = 'Monthly';
        wrapper.statusCode = 'AC';
        wrapper.statusDescription = 'Active';
        wrapper.listPrice = 250000.00;
        wrapper.currencyCode = 'USD';
        wrapper.isShowAddressOnInternet = true;
        wrapper.isHideListPrice = false;
        wrapper.isNewConstruction = false;
        wrapper.isShowOnInternet = true;
        wrapper.providerIdentifier = '1234567890';
        wrapper.neighborhood = new List<String>{'Downtown', 'Riverside'};

        // Add property details
        wrapper.propertyDetails = new PropertyListingWrapper_Anywhere.cls_propertyDetails();
        wrapper.propertyDetails.propertyName = 'Sunset Villa';
        wrapper.propertyDetails.typeCode = 'R';
        wrapper.propertyDetails.typeDescription = 'Residential';
        wrapper.propertyDetails.subtypeCode = 101;
        wrapper.propertyDetails.subtypeDescription = 'Condo';
        wrapper.propertyDetails.noOfBedrooms = 3;
        wrapper.propertyDetails.fullBath = 2;
        wrapper.propertyDetails.buildingArea = 1500;
        wrapper.propertyDetails.buildingAreaUnitCode = 'SQFT';
        wrapper.propertyDetails.buildingAreaUnitDescription = 'Square Feet';

        // Add location
        wrapper.propertyDetails.location = new PropertyListingWrapper_Anywhere.cls_location();
        wrapper.propertyDetails.location.latitude = 40.7128;
        wrapper.propertyDetails.location.longitude = -74.0060;
        wrapper.propertyDetails.location.city = 'New York';
        wrapper.propertyDetails.location.countryCode = 'US';
        wrapper.propertyDetails.location.countryName = 'United States';
        wrapper.propertyDetails.location.addressLine1 = '123 Main St';
        wrapper.propertyDetails.location.postalCode = '10001';

        // Add office
        wrapper.office = new PropertyListingWrapper_Anywhere.cls_office();
        wrapper.office.officeGuid = 'office-001';

        // Add agent
        PropertyListingWrapper_Anywhere.cls_listingAgents agent = new PropertyListingWrapper_Anywhere.cls_listingAgents();
        agent.companyStaffGuid = 'staff-001';
        agent.sequenceNumber = 1;
        agent.isPrimary = true;

        agent.primaryOffice = new PropertyListingWrapper_Anywhere.cls_primaryOffice();
        agent.primaryOffice.officeGuid = 'office-guid-001';
        wrapper.listingAgents = new List<PropertyListingWrapper_Anywhere.cls_listingAgents>{ agent };

        // Add media
        PropertyListingWrapper_Anywhere.cls_media media = new PropertyListingWrapper_Anywhere.cls_media();
        media.sequenceNumber = 1;
        media.category = 'Listing Photo';
        media.url = 'http://example.com/image.jpg';
        media.caption = 'Front View';
        media.description = 'Nice view';
        media.formatCode = 'UR';
        wrapper.media = new List<PropertyListingWrapper_Anywhere.cls_media>{ media };

        // Add remarks
        PropertyListingWrapper_Anywhere.cls_remarks remark = new PropertyListingWrapper_Anywhere.cls_remarks();
        remark.remarkTypeCode = 14;
        remark.remarkTypeDescription = 'Description';
        remark.languageCode = 'en';
        remark.languageName = 'English';
        remark.remark = 'Beautiful property!';
        remark.htmlRemark = '<p>Beautiful property!</p>';
        wrapper.remarks = new List<PropertyListingWrapper_Anywhere.cls_remarks>{ remark };

        // Add websites
        PropertyListingWrapper_Anywhere.cls_websites site = new PropertyListingWrapper_Anywhere.cls_websites();
        site.websiteTypeCode = 'BU';
        site.url = 'http://example.com';
        site.contentLanguageCode = 'en';
        site.contentLanguageName = 'English';
        wrapper.websites = new List<PropertyListingWrapper_Anywhere.cls_websites>{ site };

        // Add additional details
        wrapper.additionalDetails = new PropertyListingWrapper_Anywhere.cls_additionalDetails();
        wrapper.additionalDetails.expiresOn = '2025-12-31T23:59:59Z';

        // Serialize to JSON
        String jsonOutput = JSON.serialize(wrapper);

        System.assert(!String.isBlank(jsonOutput), 'Wrapper should serialize successfully');
    }
}