/**
 * -----------------------------------------------------------------------------
 * Class Name   : AutoConvertLeads_ExistingContact
 * Created By   : [Your Name or Initials]
 * Created Date : [2025-06-29]
 * Description  : Invocable class used for converting a Lead into an existing 
 *                Contact and associating it with the Contact's Account.
 * 
 *                This is typically used in automation tools like Flows or 
 *                Process Builder, where a Lead needs to be programmatically
 *                converted and matched with an existing Contact (and Account).
 *
 * Last Modified By   : [Modifier Name or Initials]
 * Last Modified Date : [Last Modified Date]
 * Version             : 1.0
 * -----------------------------------------------------------------------------
 */
public class AutoConvertLeads_ExistingContact {
   
    @InvocableMethod(label = 'Convert Lead Method for existing Contact') 
    public static void leadConvertInto_existingContact(
        List<variableInnerClass> requestList){
        
        system.debug('*** Method Start: leadConvertInto_existingContact ***');
        system.debug('Input requestList size: ' + requestList.size());
        system.debug('Input requestList contents: ' + JSON.serializePretty(requestList));
        
        if (requestList == null || requestList.isEmpty()) {
            system.debug('*** ERROR: requestList is null or empty! ***');
            return;
        }

        variableInnerClass inputData = requestList[0];

        Lead leadObj = inputData.objLead;
        system.debug('leadObj: ' + JSON.serializePretty(leadObj));
        
        Contact contactObj = inputData.objContact;
        system.debug('contactObj: ' + JSON.serializePretty(contactObj));
        
        if (leadObj == null || contactObj == null) {
            system.debug('*** ERROR: leadObj or contactObj is null! ***');
            return;
        }

        // Fetch Converted Lead Status
        LeadStatus CLeadStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        system.debug('Converted Lead Status: ' + CLeadStatus);

        try {
            // Create LeadConvert instance
            Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(leadObj.Id);
            lc.setConvertedStatus(CLeadStatus.MasterLabel);
            lc.setContactId(contactObj.Id); // Associate with existing contact
            lc.setAccountId(contactObj.AccountId); // Use contact's account
            lc.setDoNotCreateOpportunity(true);

            system.debug('LeadConvert configuration:');
            system.debug(' - LeadId: ' + leadObj.Id);
            system.debug(' - ContactId: ' + contactObj.Id);
            system.debug(' - AccountId: ' + contactObj.AccountId);
            system.debug(' - ConvertedStatus: ' + CLeadStatus.MasterLabel);

            // Convert the Lead
            Database.LeadConvertResult lcr = Database.convertLead(lc);
            system.debug('LeadConvertResult:');
            system.debug(' - isSuccess: ' + lcr.isSuccess());
            system.debug(' - getLeadId: ' + lcr.getLeadId());
            system.debug(' - getContactId: ' + lcr.getContactId());
            system.debug(' - getAccountId: ' + lcr.getAccountId());
            system.debug(' - getOpportunityId: ' + lcr.getOpportunityId());

        } catch (Exception e) {
            system.debug('*** ERROR during lead conversion: ' + e.getMessage());
        }

        system.debug('*** Method End: leadConvertInto_existingContact ***');
    }
    
    public class variableInnerClass {
        @InvocableVariable(required = true)
        public Lead objLead; 
        
        @InvocableVariable(required = true)
        public Contact objContact;
    }
}