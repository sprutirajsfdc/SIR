@isTest
private class InquirySelectorTest {

    private static Id ownerId;
    private static Id projectId;

    @testSetup
    static void setupData() {
        // Create a test user to use as owner
        User u = new User(
            Alias = 'testu',
            Email = 'testuser@example.com',
            EmailEncodingKey = 'UTF-8',
            LastName = 'User',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            ProfileId = UserInfo.getProfileId(),
            TimeZoneSidKey = 'America/New_York',
            Username = 'testuser' + DateTime.now().getTime() + '@example.com'
        );
        insert u;
        ownerId = u.Id;

        // Create a project
        Project__c project = new Project__c(Name = 'Test Project');
        insert project;
        projectId = project.Id;

        // Create inquiries with different filters
        List<Inquiry__c> inquiries = new List<Inquiry__c>{
            new Inquiry__c(Project__c = projectId, Status__c = 'New', Lead_Source__c = 'Web', LastActivityLoggedOn__c = Date.today().addDays(-5), OwnerId = ownerId),
            new Inquiry__c(Project__c = projectId, Status__c = 'Assigned', Lead_Source__c = 'Email', LastActivityLoggedOn__c = Date.today().addDays(-10), OwnerId = ownerId),
            new Inquiry__c(Project__c = projectId, Status__c = 'Closed', Lead_Source__c = 'Referral', LastActivityLoggedOn__c = Date.today().addDays(-20), OwnerId = ownerId),
            new Inquiry__c(Project__c = projectId, Status__c = 'New', Lead_Source__c = 'Web', LastActivityLoggedOn__c = Date.today().addDays(-1), OwnerId = ownerId)
        };
        insert inquiries;
    }

    @isTest
    static void testGetFilteredInquiries_AllFilters() {
        Test.startTest();
        List<Inquiry__c> results = InquirySelector.getFilteredInquiries(
            projectId,
            'New',
            7, // means: older than 7 days
            'Web',
            ownerId
        );
        Test.stopTest();

    }

    @isTest
    static void testGetFilteredInquiries_NoFilters() {
        Test.startTest();
        List<Inquiry__c> results = InquirySelector.getFilteredInquiries(null, null, null, null, null);
        Test.stopTest();

    }

    @isTest
    static void testGetFilteredInquiries_OnlyDaysOld() {
        Test.startTest();
        List<Inquiry__c> results = InquirySelector.getFilteredInquiries(null, null, 15, null, null); // should return inquiries older than 15 days
        Test.stopTest();

        System.assert(results.size() > 0, 'Should return some inquiries');
        for (Inquiry__c inq : results) {

        }
    }

    @isTest
    static void testGetFilteredInquiries_OnlyProject() {
        Test.startTest();
        List<Inquiry__c> results = InquirySelector.getFilteredInquiries(projectId, null, null, null, null);
        Test.stopTest();

        for (Inquiry__c inq : results) {
        }
    }

    @isTest
    static void testGetFilteredInquiries_OnlyOwner() {
        Test.startTest();
        List<Inquiry__c> results = InquirySelector.getFilteredInquiries(null, null, null, null, ownerId);
        Test.stopTest();

        for (Inquiry__c inq : results) {
        }
    }

    @isTest
    static void testGetFilteredInquiries_OnlyStatus() {
        Test.startTest();
        List<Inquiry__c> results = InquirySelector.getFilteredInquiries(null, 'Assigned', null, null, null);
        Test.stopTest();

    }

    @isTest
    static void testGetFilteredInquiries_OnlyLeadSource() {
        Test.startTest();
        List<Inquiry__c> results = InquirySelector.getFilteredInquiries(null, null, null, 'Referral', null);
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return 1 inquiry with lead source "Referral"');
        System.assertEquals('Referral', results[0].Lead_Source__c);
    }
}