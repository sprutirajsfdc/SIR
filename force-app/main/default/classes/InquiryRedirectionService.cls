public with sharing class InquiryRedirectionService {
    public class RedirectionInput {
        @AuraEnabled public List<Id> inquiryIds { get; set; }
        @AuraEnabled public String assignmentType { get; set; }
        @AuraEnabled public List<Id> userIds { get; set; }
        @AuraEnabled public Id groupId { get; set; }
        @AuraEnabled public Boolean updateStatus { get; set; }
        @AuraEnabled public String newStatus { get; set; }
    }

    public class RedirectResult {
        @AuraEnabled public List<Inquiry__c> success { get; set; }
        @AuraEnabled public List<RedirectionFailure> failure { get; set; }
        
        public RedirectResult() {
            success = new List<Inquiry__c>();
            failure = new List<RedirectionFailure>();
        }
    }

    public class RedirectionFailure {
        @AuraEnabled public Inquiry__c record { get; set; }
        @AuraEnabled public String errorMessage { get; set; }
        @AuraEnabled public String errorType { get; set; }
    }

    @AuraEnabled
    public static RedirectResult redirectInquiries(RedirectionInput input) {
        if (input == null) {
            throw new AuraHandledException('Input cannot be null');
        }

        RedirectResult result = new RedirectResult();

        if (input.inquiryIds == null || input.inquiryIds.isEmpty()) {
            throw new AuraHandledException('No inquiries selected');
        }

        List<Id> targetUserIds = new List<Id>();

        System.debug('Assignment Type: ' + input.assignmentType);
        System.debug('UserIds: ' + input.userIds);
        System.debug('GroupId: ' + input.groupId);

        if (input.assignmentType == 'group') {
            if (input.groupId == null) {
                throw new AuraHandledException('Group ID is required for group assignment');
            }
            targetUserIds = getUsersFromGroup(input.groupId);
            System.debug('Users from Group: ' + targetUserIds);
            if (targetUserIds.isEmpty()) {
                throw new AuraHandledException('No valid users found in the specified group');
            }
        } else if (input.assignmentType == 'users') {
            if ((input.userIds == null || input.userIds.isEmpty())) {
                throw new AuraHandledException('No valid users found for user assignment');
            }
            targetUserIds.addAll(input.userIds);
            System.debug('Users for direct assignment: ' + targetUserIds);
        } else {
            throw new AuraHandledException('Unsupported assignment type: ' + input.assignmentType);
        }

        List<Inquiry__c> inquiriesToUpdate = getInquiries(input.inquiryIds);
        List<Inquiry_Redirection__c> redirections = new List<Inquiry_Redirection__c>();

        Integer currentIndex = 0;
        Integer groupUserCount = targetUserIds.size();

        if (input.assignmentType == 'group') {
            currentIndex = getLastAssignedIndex(input.groupId);
        }

        for (Inquiry__c inq : inquiriesToUpdate) {
            try {
                Id previousOwner = inq.OwnerId;
                Id newOwner;
                if(input.assignmentType == 'group'){  //Addded if for round robin user update
             		newOwner= targetUserIds[Math.mod(currentIndex, groupUserCount)];
                }
                else{ //Addded else for round robin user update
                    if(currentIndex==targetUserIds.size()){  
                        currentIndex=0;
                    }
                    newOwner=targetUserIds[currentIndex];
                }
                currentIndex++;

                inq.OwnerId = newOwner;

                if (input.updateStatus && String.isNotBlank(input.newStatus)) {
                    inq.Status__c = input.newStatus;
                }

                Inquiry_Redirection__c redirectionRecord = new Inquiry_Redirection__c(
                    Inquiry__c = inq.Id,
                    Old_Owner__c = previousOwner,
                    New_Inquiry_Owner__c = newOwner,
                    Re_Assigned_By__c = UserInfo.getUserId(),
                    Re_Assigned_Date__c = System.now(),
                    Inquiry_Redirection_Count__c = 1
                );

                if (input.assignmentType == 'group') {
                    redirectionRecord.Assignment_Group__c = input.groupId;
                }

                redirections.add(redirectionRecord);
                result.success.add(inq);
            } catch (Exception e) {
                RedirectionFailure failure = new RedirectionFailure();
                failure.record = inq;
                failure.errorMessage = 'Failed to reassign: ' + e.getMessage();
                failure.errorType = e.getTypeName();
                result.failure.add(failure);
            }
        }

        try {
            if (!result.success.isEmpty()) {
                update result.success;
            }

            if (!redirections.isEmpty()) {
                insert redirections;
            }

            if (input.assignmentType == 'group') {
                Integer newIndex = Math.mod(currentIndex, groupUserCount);
                updateLastAssignedIndex(input.groupId, newIndex);
            }

        } catch (DmlException e) {
            // Handle database errors
            for (Integer i = 0; i < e.getNumDml(); i++) {
                RedirectionFailure failure = new RedirectionFailure();
                failure.errorMessage = 'Database error: ' + e.getDmlMessage(i);
                failure.errorType = 'DML_EXCEPTION';
                
                if (i < result.success.size()) {
                    failure.record = result.success[i];
                }
                result.failure.add(failure);
            }
            result.success.clear();
        } catch (Exception e) {
            RedirectionFailure failure = new RedirectionFailure();
            failure.errorMessage = 'System error: ' + e.getMessage();
            failure.errorType = e.getTypeName();
            result.failure.add(failure);
            result.success.clear();
        }

        return result;
    }

    private static List<Id> getTargetUsers(RedirectionInput input) {
        if (input.assignmentType == 'group') {
            return getUsersFromGroup(input.groupId);
        } else {
            return input.userIds != null ? input.userIds : new List<Id>();
        }
    }

    private static Integer getLastAssignedIndex(Id groupId) {
        Assignment_Group__c groupRecord = [
            SELECT Id, Last_Assigned_Index__c
            FROM Assignment_Group__c
            WHERE Id = :groupId
            LIMIT 1
        ];

        if (String.isNotBlank(groupRecord.Last_Assigned_Index__c)) {
            try {
                return Integer.valueOf(groupRecord.Last_Assigned_Index__c);
            } catch (Exception e) {
                System.debug('Invalid Last_Assigned_Index__c value, defaulting to 0');
                return 0;
            }
        }
        return 0;
    }

    private static void updateLastAssignedIndex(Id groupId, Integer newIndex) {
        Assignment_Group__c groupUpdate = new Assignment_Group__c(
            Id = groupId,
            Last_Assigned_Index__c = String.valueOf(newIndex)
        );
        update groupUpdate;
    }

    private static List<Id> getUsersFromGroup(Id groupId) {
        List<Id> userIds = new List<Id>();
        for (Assignment_Group_Member__c member : [
            SELECT User__c
            FROM Assignment_Group_Member__c
            WHERE Assignment_Group__c = :groupId
            WITH SECURITY_ENFORCED
            ORDER BY LastModifiedDate DESC
        ]) {
            userIds.add(member.User__c);
        }
        return userIds;
    }

    private static List<Inquiry__c> getInquiries(List<Id> inquiryIds) {
        return [
            SELECT Id, OwnerId, Status__c, Owner.Name, Project__r.Name, Project__c, LastActivityLoggedOn__c
            FROM Inquiry__c
            WHERE Id IN :inquiryIds
            WITH SECURITY_ENFORCED
        ];
    }
}