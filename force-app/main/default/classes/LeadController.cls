public class LeadController {
 //UK lead 
@AuraEnabled(cacheable=true)
public static List<Inquiry__c> getPropertiesUk() {
     List<Inquiry__c> units = [
             SELECT Id, Name, Inquiry_Type__c, Property_Type__c, Status__c,Contact_Name__c,Contact_Email__c,Contact_Mobile__c,Contact__c,
                     Community_Propertyfinder__c, Bedrooms_min__c, 
                     Bedrooms_max__c, Price_max__c, Price_min__c,Sub_Community_Propertyfinder__c,
                     CreatedDate, LastActivityLoggedOn__c, Sharing_Rule__c
             FROM Inquiry__c 
             WHERE Inquiry_Type__c IN ('Buyer', 'Tenant') 
             AND Owner.FirstName NOT IN ('Kevin', 'Placid', 'Gazelle', 'Benedict', 'George', 'Neil', 'Marcel', 'Rohal', 'Haydee', 'Finance', 'Chris', 'Joyce', 'Sybial')
			 AND Owner.Name NOT IN ('Dead Leads UAE', 'Dead Leads KSA','Dead Leads UK')
       		 AND Do_Not_Call__c != true
             AND (
                 (LastActivityLoggedOn__c < LAST_N_DAYS:1 AND Status__c = 'Engaged')
                      OR (LastActivityLoggedOn__c < LAST_N_DAYS:30 AND Status__c = 'Engaged')
                      OR (LastActivityLoggedOn__c < LAST_N_DAYS:7 AND (Status__c IN ('Viewing', 'Offering', 'New Lead')))
                      OR (Status__c = 'Lost') 
                  )
];
 System.debug('Fetched units: ' + units);
return units;
}
@AuraEnabled(cacheable=true)
    public static List<Inquiry__c> getProjects() {
        return [SELECT Id, Name FROM Inquiry__c];
    }
    @AuraEnabled(cacheable=true)
    public static List<Inquiry__c> getCommunities() {
        return [SELECT Id, Name,Community_Propertyfinder__c FROM Inquiry__c];
    }
    @AuraEnabled(cacheable=true)
    public static List<ComboOption> getPicklistValues(String objectApiName, String fieldApiName) {
        Map<String, Schema.SObjectType> gd = Schema.getGlobalDescribe();
        Schema.SObjectType sobjType = gd.get(objectApiName);
        Schema.DescribeSObjectResult describeSObjectResult = sobjType.getDescribe();
        Schema.DescribeFieldResult fieldResult = describeSObjectResult.fields.getMap().get(fieldApiName).getDescribe();

        List<ComboOption> options = new List<ComboOption>();
        for (Schema.PicklistEntry pe : fieldResult.getPicklistValues()) {
            options.add(new ComboOption(pe.getLabel(), pe.getValue()));
        }
        return options;
    }

    public class ComboOption {
        @AuraEnabled public String label {get; set;}
        @AuraEnabled public String value {get; set;}

        public ComboOption(String label, String value) {
            this.label = label;
            this.value = value;
        }
    }
}