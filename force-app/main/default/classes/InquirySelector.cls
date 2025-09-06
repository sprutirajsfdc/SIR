// InquirySelector.cls
public with sharing class InquirySelector {
    @AuraEnabled(cacheable=true)
public static List<Inquiry__c> getFilteredInquiries(Id projectId, String status, Integer daysOld, String leadSource, Id ownerId) {
    String query = 'SELECT Id, Name, Project__c,Lead_Source__c, Project__r.Name, Status__c, ' +
                  'LastActivityLoggedOn__c, OwnerId, Owner.Name ' +
                  'FROM Inquiry__c ';

    List<String> conditions = new List<String>();
    if (projectId != null) conditions.add('Project__c = :projectId');
    if (String.isNotBlank(status)) conditions.add('Status__c = :status');
    if (daysOld != null) conditions.add('LastActivityLoggedOn__c < LAST_N_DAYS:' + daysOld);
    if (String.isNotBlank(leadSource)) conditions.add('Lead_Source__c = :leadSource');
    if (ownerId != null) conditions.add('OwnerId = :ownerId'); // ✅ Add this line

    if (!conditions.isEmpty()) {
        query += ' WHERE ' + String.join(conditions, ' AND ');
    }

    query += ' ORDER BY LastActivityLoggedOn__c DESC LIMIT 1000';

    return Database.query(query);
}

}