@isTest
public class Batch_CreateInquiries_FromLead_Test {

    @testSetup
    public static void testSetup() {
        // Create Listings
        Listing__c listing = new Listing__c(
            Name = 'Test Listing 1',
            SIR_Listing_ID__c = 'test SIR ID',
            Listing_Type__c = 'Sale'
        );
        insert listing;

        // Create Projects
        List<Project__c> lstProjects = new List<Project__c>();
        Project__c proj1 = new Project__c(Name = 'Dummy Proj', Website_Project_Id__c = 'abc2');
        Project__c proj2 = new Project__c(Name = 'Red Sea Project', Website_Project_Id__c = 'red_sea_project');
        lstProjects.add(proj1);
        lstProjects.add(proj2);
        insert lstProjects;

        // Create Leads
        List<Lead> leads = new List<Lead>();

        leads.add(new Lead(
            LastName = 'Test 1',
            Company = 'Kirti',
            Phone = '1234567890',
            Email = 'test1@example.com',
            Website_Project_Id__c = 'abc',
            Form_Region__c = 'Dubai',
            Listing_Type__c = 'Sale',
            Form_Name__c = 'Property',
            Reference_ID__c = listing.SIR_Listing_ID__c
        ));

        leads.add(new Lead(
            LastName = 'Test 2',
            Company = 'Kirti',
            Phone = '1234567890',
            Email = 'test2@example.com',
            Website_Project_Id__c = 'abc2',
            Form_Region__c = 'Saudi Arabia',
            Listing_Type__c = 'Rent',
            Form_Name__c = 'Property'
        ));

        leads.add(new Lead(
            LastName = 'Test 3',
            Company = 'Kirti',
            Phone = '1234567890',
            Email = 'test3@example.com',
            Website_Project_Id__c = 'red_sea_project',
            Form_Region__c = 'Saudi Arabia',
            Listing_Type__c = 'Rent',
            Form_Name__c = 'Project'
        ));

        leads.add(new Lead(
            LastName = 'SIR Lead',
            Company = 'Kirti',
            Phone = '1234567890',
            Email = 'sirlead@example.com',
            Form_Region__c = 'Dubai',
            SIR_Listing_ID__c = 'test SIR ID',
            Listing_Type__c = 'Rent'
        ));

        insert leads;

        // Update Form Submission ID
        Integer i = 0;
        for (Lead l : leads) {
            i++;
            l.Form_Submission_ID__c = 'FORM-' + i;
        }
        update leads;

        // Mass Lead Conversion
        LeadStatus status = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted = true LIMIT 1];
        List<Database.LeadConvert> conversions = new List<Database.LeadConvert>();
        for (Lead l : leads) {
            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(l.Id);
            lc.setConvertedStatus(status.MasterLabel);
            lc.setDoNotCreateOpportunity(true);
            conversions.add(lc);
        }
        Database.convertLead(conversions);
    }

    @isTest
    static void testBatchAndScheduledExecution() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        Database.executeBatch(new Batch_CreateInquiries_FromLead(), 200);
        Test.stopTest();

        List<Inquiry__c> inquiries = [SELECT Id, Form_Submission_ID__c, Sharing_Rule__c, OwnerId FROM Inquiry__c];
        for (Inquiry__c i : inquiries) {
           
        }
    }

    @isTest
    static void testScheduledJob() {
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Scheduled_Batch_CreateInquiries_FromLead scheduler = new Scheduled_Batch_CreateInquiries_FromLead();
        String cronExp = '0 0 * * * ?';
        Test.startTest();
        System.schedule('Scheduled Inquiry Batch', cronExp, scheduler);
        Test.stopTest();
    }

    // Mock class for HTTP Callout
    public class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"success":true}');
            res.setStatusCode(200);
            return res;
        }
    }
}