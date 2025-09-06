/**
* @description Trigger on the Contact object to automate actions after DML operations.
* This trigger orchestrates calls to various handler classes based on the trigger context,
* ensuring business logic is executed efficiently and adheres to best practices (e.g., "trigger handler" pattern).
*
* @author Your Name / Team Name sp
* @date may 03, 2025 
*/
/** PLEASE DO NOT CHANGE THE CODE WITHOUT INFORMED OR NECESSARY APPROVAL **/
trigger ContactTrigger on Contact (after insert, after update, before update) {
    
    if (Trigger.isBefore && Trigger.isUpdate) {
        for (Contact lead : Trigger.new) {
            if (lead.Job_Title__c != null || lead.Profile_Picture__c != null || lead.Career_History__c != null || lead.Linkedin_Link__c != null
                || lead.Company_LinkedIn__c != null || lead.Company_Domain_Name__c != null ||
                lead.Contact_Number_Verified__c != null || lead.Country_Code__c != null) {
                lead.Enriched_Information__c = true;
            }
            if (lead.Affordability_Status__c == 'true') {
                lead.High_Profile_Client__c = true;
            }
        }
    }

    if (Trigger.isAfter) {
        if (Trigger.isInsert) {
            System.debug('ContactTrigger: Executing after insert logic.');
            ContactHandler.handleAfterInsert(Trigger.new);
            for (Contact lead : Trigger.new) {
                if (lead.LastName != null) {
                    if (lead.Sharing_Rule__c == 'Red Sea Global') {
                        RSG_Webhookcontroller.sendToClay(lead.Id);
                    } else {
                        ksa_Webhookcontroller.sendToClay(lead.Id);
                    }
                }
            }
        }

        if (Trigger.isUpdate) {
            System.debug('ContactTrigger: Executing after update logic.');
            ContactFieldtracking.trackChanges(Trigger.new, Trigger.old);
            // Do NOT modify records here
        }
    }
}