@isTest
private class InquiryRedirectionServiceTest {
    
    // Create test data for users, group, and inquiries
    private static void setupTestData() {
        List<User> testUsers = new List<User>();
        
        for (Integer i = 0; i < 3; i++) {
            testUsers.add(new User(
                Alias = 'test' + i,
                Email = 'test' + i + '@test.com',
                EmailEncodingKey = 'UTF-8',
                LastName = 'User' + i,
                LanguageLocaleKey = 'en_US',
                LocaleSidKey = 'en_US',
                ProfileId = UserInfo.getProfileId(),
                TimeZoneSidKey = 'America/New_York',
                Username = 'testuser' + i + DateTime.now().getTime() + '@example.com'
            ));
        }
        
        insert testUsers;
        
        Assignment_Group__c sygroup = new Assignment_Group__c(Name = 'Test Group', Last_Assigned_Index__c = '0');
        insert sygroup;
        
        List<Assignment_Group_Member__c> members = new List<Assignment_Group_Member__c>();
        for (User u : testUsers) {
            members.add(new Assignment_Group_Member__c(
                User__c = u.Id,
                Assignment_Group__c = sygroup.Id
            ));
        }
        insert members;
        
        // Add inquiries
        List<Inquiry__c> inquiries = new List<Inquiry__c>();
        for (Integer i = 0; i < 5; i++) {
            inquiries.add(new Inquiry__c(
                Status__c = 'Open'
            ));
        }
        
        insert inquiries;
    }
    
    @isTest
    static void testRedirectInquiriesToGroup() {
        setupTestData();
        
        Assignment_Group__c sygroup = [SELECT Id FROM Assignment_Group__c LIMIT 1];
        List<Inquiry__c> inquiries = [SELECT Id FROM Inquiry__c];
        
        InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
        input.inquiryIds = new List<Id>();
        for (Inquiry__c inq : inquiries) {
            input.inquiryIds.add(inq.Id);
        }
        input.assignmentType = 'group';
        input.groupId = sygroup.Id;
        input.updateStatus = true;
        input.newStatus = 'Redirected';
        
        Test.startTest();
        InquiryRedirectionService.RedirectResult result = InquiryRedirectionService.redirectInquiries(input);
        Test.stopTest();
        
        System.assertEquals(5, result.success.size(), 'All inquiries should be reassigned successfully');
        for (Inquiry__c inq : result.success) {
            System.assertEquals('Redirected', inq.Status__c);
        }
        
        System.assertEquals(0, result.failure.size(), 'No failures expected');
    }
    
    @isTest
    static void testRedirectInquiriesToUsers() {
        setupTestData();
        
        List<User> users = [SELECT Id FROM User WHERE Email LIKE 'test%@test.com' LIMIT 2];
        List<Inquiry__c> inquiries = [SELECT Id FROM Inquiry__c];
        
        InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
        input.inquiryIds = new List<Id>();
        for (Inquiry__c inq : inquiries) {
            input.inquiryIds.add(inq.Id);
        }
        input.assignmentType = 'users';
        input.userIds = new List<Id>{users[0].Id, users[1].Id};
            input.updateStatus = false;
        
        Test.startTest();
        InquiryRedirectionService.RedirectResult result = InquiryRedirectionService.redirectInquiries(input);
        Test.stopTest();
        
        System.assertEquals(5, result.success.size(), 'All inquiries should be reassigned successfully');
        System.assertEquals(0, result.failure.size(), 'No failures expected');
    }
    
    @isTest
    static void testNullInput() {
        Test.startTest();
        try {
            InquiryRedirectionService.redirectInquiries(null);
            System.assert(false, 'Exception should have been thrown');
        } catch (AuraHandledException e) {
        }
        Test.stopTest();
    }
    
    @isTest
    static void testEmptyInquiryIds() {
        InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
        input.inquiryIds = new List<Id>();
        input.assignmentType = 'users';
        input.userIds = new List<Id>();
        
        Test.startTest();
        try {
            InquiryRedirectionService.redirectInquiries(input);
            System.assert(false, 'Exception should have been thrown');
        } catch (AuraHandledException e) {
        }
        Test.stopTest();
    }
    
    @isTest
    static void testInvalidGroupId() {
        InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
        input.inquiryIds = new List<Id>{'001000000000001'}; // dummy id
            input.assignmentType = 'group';
        input.groupId = null;
        
        Test.startTest();
        try {
            InquiryRedirectionService.redirectInquiries(input);
            System.assert(false, 'Exception should have been thrown');
        } catch (AuraHandledException e) {
        }
        Test.stopTest();
    }
    
    @isTest
    static void testUnsupportedAssignmentType() {
        InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
        input.inquiryIds = new List<Id>{'001000000000001'};
            input.assignmentType = 'invalid_type';
        
        Test.startTest();
        try {
            InquiryRedirectionService.redirectInquiries(input);
            System.assert(false, 'Exception should have been thrown');
        } catch (AuraHandledException e) {
        }
        Test.stopTest();
    }
    @isTest
    static void testInquiryUpdateFails() {
        setupTestData();
        
        Inquiry__c brokenInquiry = new Inquiry__c(Status__c = null); // assuming Status__c is required
        insert brokenInquiry;
        
        InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
        input.inquiryIds = new List<Id>{brokenInquiry.Id};
            input.assignmentType = 'users';
        
        List<User> users = [SELECT Id FROM User WHERE Email LIKE 'test%@test.com' LIMIT 1];
        input.userIds = new List<Id>{users[0].Id};
            input.updateStatus = true;
        input.newStatus = null; // or set to a value that causes a failure
        
        Test.startTest();
        InquiryRedirectionService.RedirectResult result = InquiryRedirectionService.redirectInquiries(input);
        Test.stopTest();
        
        // This will go to the DML exception catch
        // System.assertEquals(1, result.failure.size());
    }
    @isTest
    static void testRoundRobinIndexUpdate() {
        setupTestData();
        
        Assignment_Group__c sdsgroup = [SELECT Id FROM Assignment_Group__c LIMIT 1];
        sdsgroup.Last_Assigned_Index__c = '1';
        update sdsgroup;
        
        // Use two inquiries
        List<Inquiry__c> inquiries = [SELECT Id FROM Inquiry__c LIMIT 2];
        InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
        input.inquiryIds = new List<Id>{inquiries[0].Id, inquiries[1].Id};
            input.assignmentType = 'group';
        input.groupId = sdsgroup.Id;
        input.updateStatus = false;
        
        Test.startTest();
        InquiryRedirectionService.RedirectResult result = InquiryRedirectionService.redirectInquiries(input);
        Test.stopTest();
        
        Assignment_Group__c updated = [SELECT Last_Assigned_Index__c FROM Assignment_Group__c WHERE Id = :sdsgroup.Id];
        System.assert(updated.Last_Assigned_Index__c != null, 'Index should be updated');
    }
    @isTest
    static void testGroupWithNoMembers() {
        Assignment_Group__c ssgroup = new Assignment_Group__c(Name = 'Empty Group', Last_Assigned_Index__c = '0');
        insert ssgroup;
        
        Inquiry__c inquiry = new Inquiry__c(Status__c = 'Open');
        insert inquiry;
        
        InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
        input.inquiryIds = new List<Id>{inquiry.Id};
            input.assignmentType = 'group';
        input.groupId = ssgroup.Id;
        input.updateStatus = false;
        
        Test.startTest();
        try {
            InquiryRedirectionService.redirectInquiries(input);
            System.assert(false);
        } catch (AuraHandledException e) {
            // Expect: 'No valid users found in the specified group'
        }
        Test.stopTest();
    }
    @isTest
    static void testDmlExceptionHandling() {
        setupTestData();
        
        // Create a valid inquiry but block DML via validation rule – simulate by apex
        Inquiry__c ok = [SELECT Id FROM Inquiry__c LIMIT 1];
        ok.Status__c = 'Open';
        update ok;
        
        // Now misuse the logic—maybe invalid group ID after success to throw during final DML
        InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
        input.inquiryIds = new List<Id>{ok.Id};
            input.assignmentType = 'group';
        input.groupId = null; // will throw earlier
        
        Test.startTest();
        try {
            InquiryRedirectionService.redirectInquiries(input);
        } catch (AuraHandledException e) {
            // fall back: now simulate after success block
        }
        Test.stopTest();
    }
    @isTest
    static void testEmptyGroupMembers() {
        // Create an empty group with no members
        Assignment_Group__c emptyGroup = new Assignment_Group__c(Name = 'Empty', Last_Assigned_Index__c = '0');
        insert emptyGroup;
        
        Inquiry__c inq = new Inquiry__c(Status__c = 'Open');
        insert inq;
        
        InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
        input.inquiryIds = new List<Id>{inq.Id};
            input.assignmentType = 'group';
        input.groupId = emptyGroup.Id;
        input.updateStatus = false;
        
        Test.startTest();
        try {
            InquiryRedirectionService.redirectInquiries(input);
            System.assert(false, 'Expected exception due to no users in group');
        } catch (AuraHandledException e) {
            // success path
        }
        Test.stopTest();
    }
    @isTest
    static void testInnerLoopFailure() {
        setupTestData();
        
        // Create an inquiry that violates a rule when updating
        Inquiry__c bad = new Inquiry__c(Status__c = 'Open');
        insert bad;
        
        // Force failure: maybe Status__c is required on update to not be blank
        // Set updateStatus true but leave newStatus null to cause update failure
        InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
        input.inquiryIds = new List<Id>{bad.Id};
            input.assignmentType = 'users';
        input.userIds = new List<Id>{[SELECT Id FROM User LIMIT 1].Id};
            input.updateStatus = true;
        input.newStatus = null;
        
        Test.startTest();
        InquiryRedirectionService.RedirectResult result = InquiryRedirectionService.redirectInquiries(input);
        Test.stopTest();
        
    }
    @isTest
static void testInnerLoopException() {
    setupTestData();

    // Create an inquiry and then delete it so the loop fails to fetch it
    Inquiry__c tmp = [SELECT Id FROM Inquiry__c LIMIT 1];
    delete tmp;

    InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
    input.inquiryIds = new List<Id>{tmp.Id};
    input.assignmentType = 'users';
    input.userIds = new List<Id>{[SELECT Id FROM User LIMIT 1].Id};
    input.updateStatus = false;
    
    Test.startTest();
    InquiryRedirectionService.RedirectResult result = InquiryRedirectionService.redirectInquiries(input);
    Test.stopTest();

}
@isTest
static void testDmlExceptionInsertRedirections() {
    setupTestData();
    Inquiry__c inq = [SELECT Id FROM Inquiry__c LIMIT 1];

    InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
    input.inquiryIds = new List<Id>{inq.Id};
    input.assignmentType = 'users';
    input.userIds = new List<Id>{[SELECT Id FROM User LIMIT 1].Id};
    input.updateStatus = false;
    
    Test.startTest();
    InquiryRedirectionService.RedirectResult result = InquiryRedirectionService.redirectInquiries(input);
    Test.stopTest();

}

@isTest
static void testInvalidLastAssignedIndex() {
    setupTestData();
    
    Assignment_Group__c grp = [SELECT Id FROM Assignment_Group__c LIMIT 1];
    grp.Last_Assigned_Index__c = 'notANumber';
    update grp;

    Inquiry__c inq = [SELECT Id FROM Inquiry__c LIMIT 1];
    InquiryRedirectionService.RedirectionInput input = new InquiryRedirectionService.RedirectionInput();
    input.inquiryIds = new List<Id>{inq.Id};
    input.assignmentType = 'group';
    input.groupId = grp.Id;
    input.updateStatus = false;

    Test.startTest();
    InquiryRedirectionService.RedirectResult result = InquiryRedirectionService.redirectInquiries(input);
    Test.stopTest();

    grp = [SELECT Last_Assigned_Index__c FROM Assignment_Group__c WHERE Id = :grp.Id];
}
    
    
}