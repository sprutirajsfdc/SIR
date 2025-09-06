@isTest
public class StatusCommentControllerTest {

    @isTest
    static void testUpdateStatusAndComment() {

        Call_Detail__c callDetail = new Call_Detail__c(
            Status__c = 'Open',
            Resolution_Comments__c = 'Open'
        );
        insert callDetail;

        Test.startTest();
        StatusCommentController.updateStatusAndComment(callDetail.Id, 'Resolved', 'Issue resolved successfully');
        Test.stopTest();

        Call_Detail__c updatedCallDetail = [SELECT Status__c, Resolution_Comments__c FROM Call_Detail__c WHERE Id = :callDetail.Id];


        System.assertEquals('Resolved', updatedCallDetail.Status__c, 'Status should be updated to Closed');
        System.assertEquals('Issue resolved successfully', updatedCallDetail.Resolution_Comments__c, 'Resolution comment should be updated');
    }
}