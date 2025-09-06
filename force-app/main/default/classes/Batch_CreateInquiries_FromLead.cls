global class Batch_CreateInquiries_FromLead implements Database.Batchable<SObject> {

    global List<Inquiry__c> lstInquiries = new List<Inquiry__c>();

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator([
            SELECT Id, Agent_Email__c, Message__c, Agent_Name__c, Bathrooms__c, Bedrooms__c, Community__c, Name,
                   Email, SIR_Listing_ID__c, Sub_Community__c, Form_Location__c, Form_Name__c, Form_Region__c,
                   Form_Submission_ID__c, MobilePhone, Listing_Type__c, Project_Name__c, Property_City__c,
                   Property_Name__c, Property_Type__c, UTM_Placement__c, UTM_Platform__c, Reference_ID__c,
                   SystemIsIndividual__c, URL__c, UTM_Campaign__c, ConvertedContactId, UTM_Adgroup__c,
                   UTM_Creative__c, UTM_Keyword__c, UTM_Content__c, UTM_Medium__c, UTM_Source__c,
                   UTM_Term__c, Website_Project_Id__c, IsConverted, Preferred_Contact_Method__c,
                   Price_Min__c, Price_Max__c, Purpose_of_Investment__c, Country__c
            FROM Lead
            WHERE Form_Submission_ID__c != null AND CreatedDate = TODAY
        ]);
    }

    global void execute(Database.BatchableContext BC, List<SObject> scope) {

        if (scope == null || scope.isEmpty()) return;

        List<Lead> lstLeads = (List<Lead>) scope;
        Set<String> setLeadFormSubmIds = new Set<String>();

        for (Lead objLead : lstLeads) {
            system.debug('objLead' + objLead);
            if (String.isNotBlank(objLead.Form_Submission_ID__c)) {
                setLeadFormSubmIds.add(objLead.Form_Submission_ID__c);
            }
        }
        
        system.debug('setLeadFormSubmIds' + setLeadFormSubmIds);

        Map<String, Inquiry__c> existingInquiriesMap = new Map<String, Inquiry__c>();
        for (Inquiry__c inq : [
            SELECT Id, Form_Submission_ID__c
            FROM Inquiry__c
            WHERE Form_Submission_ID__c IN :setLeadFormSubmIds
        ]) {
            existingInquiriesMap.put(inq.Form_Submission_ID__c, inq);
        }

        Set<Lead> leadsToCreateInquiries = new Set<Lead>();
        for (Lead objLead : lstLeads) {
            if (!existingInquiriesMap.containsKey(objLead.Form_Submission_ID__c)) {
                leadsToCreateInquiries.add(objLead);
            }
        }

        if (leadsToCreateInquiries.isEmpty()) return;

        try {
            /*Map<String, User_Name__mdt> mapRegionToUser = new Map<String, User_Name__mdt>();
            for (User_Name__mdt userMdt : [
                SELECT Id, Label, User_ID__c, User_Name__c
                FROM User_Name__mdt
            ]) {
                mapRegionToUser.put(userMdt.Label, userMdt);
            }

            if (mapRegionToUser.isEmpty()) return;*/

            Map<String, RecordType> recordTypeMap = new Map<String, RecordType>();
            for (RecordType rt : [
                SELECT Id, Name, SobjectType
                FROM RecordType
                WHERE SobjectType = 'Inquiry__c'
                AND Name IN ('Sale', 'Rent', 'Exclusive Project')
            ]) {
                recordTypeMap.put(rt.Name, rt);
            }

            Set<String> formIds = new Set<String>();
            Set<String> projectIds = new Set<String>();
            Set<String> listingRefIds = new Set<String>();
            Set<String> sirListingIds = new Set<String>();

            for (Lead lead : leadsToCreateInquiries) {
                formIds.add(lead.Form_Submission_ID__c);
                if (String.isNotBlank(lead.Website_Project_Id__c)) projectIds.add(lead.Website_Project_Id__c);
                if (String.isNotBlank(lead.Reference_ID__c)) listingRefIds.add(lead.Reference_ID__c);
                if (String.isNotBlank(lead.SIR_Listing_ID__c)) sirListingIds.add(lead.SIR_Listing_ID__c);
            }

            Map<String, Listing__c> listingMap = new Map<String, Listing__c>();
            for (Listing__c listing : [
                SELECT Id, Name, Auto_Generated_broker_reference_ID__c, Listing_Type__c
                FROM Listing__c
                WHERE Auto_Generated_broker_reference_ID__c IN :listingRefIds
            ]) {
                listingMap.put(listing.Auto_Generated_broker_reference_ID__c, listing);
            }

            Map<String, Listing__c> listingMapSIR = new Map<String, Listing__c>();
            for (Listing__c listing : [
                SELECT Id, Name, Auto_Generated_broker_reference_ID__c, SIR_Listing_ID__c, Listing_Type__c
                FROM Listing__c
                WHERE SIR_Listing_ID__c IN :sirListingIds
            ]) {
                listingMapSIR.put(listing.SIR_Listing_ID__c, listing);
            }

            Map<String, Project__c> projectMap = new Map<String, Project__c>();
            for (Project__c proj : [
                SELECT Id, Name, Website_Project_Id__c
                FROM Project__c
                WHERE Website_Project_Id__c IN :projectIds
            ]) {
                projectMap.put(proj.Website_Project_Id__c, proj);
            }

            Map<Id, Listing__c> leadToListingMap = new Map<Id, Listing__c>();
            Map<Id, Project__c> leadToProjectMap = new Map<Id, Project__c>();

            for (Lead lead : leadsToCreateInquiries) {
                if (listingMap.containsKey(lead.Reference_ID__c))
                    leadToListingMap.put(lead.Id, listingMap.get(lead.Reference_ID__c));
                else if (String.isNotBlank(lead.SIR_Listing_ID__c) && listingMapSIR.containsKey(lead.SIR_Listing_ID__c))
                    leadToListingMap.put(lead.Id, listingMapSIR.get(lead.SIR_Listing_ID__c));

                if (projectMap.containsKey(lead.Website_Project_Id__c))
                    leadToProjectMap.put(lead.Id, projectMap.get(lead.Website_Project_Id__c));
            }
            
            system.debug('leadsToCreateInquiries' + leadsToCreateInquiries);

            for (Lead lead : leadsToCreateInquiries) {
                system.debug('inn' + lead.Form_Region__c);
                if (String.isBlank(lead.Form_Region__c)) continue;
                system.debug('inn' + lead);
                Inquiry__c inq = new Inquiry__c();
                inq.Form_Name__c = lead.Form_Name__c;
                inq.Form_Region__c = lead.Form_Region__c;
                inq.Form_Location__c = lead.Form_Location__c;
                inq.Form_Submission_ID__c = lead.Form_Submission_ID__c;
                inq.Message__c = lead.Message__c;
                inq.Original_UTM_Campaign__c = lead.UTM_Campaign__c;
                inq.Original_UTM_Content__c = lead.UTM_Content__c;
                inq.Original_UTM_Medium__c = lead.UTM_Medium__c;
                inq.Original_UTM_Source__c = lead.UTM_Source__c;
                inq.UTM_Ad_Group__c = lead.UTM_Adgroup__c;
                inq.UTM_Creative__c = lead.UTM_Creative__c;
                inq.UTM_Keyword__c = lead.UTM_Keyword__c;
                inq.UTM_Placement__c = lead.UTM_Placement__c;
                inq.UTM_Platform__c = lead.UTM_Platform__c;
                inq.Lead_Source__c = lead.UTM_Source__c;
                inq.channel_source__c = 'Automated Inquiry';
                inq.Channel_Source__c = 'Email';
                inq.Original_UTM_Term__c = lead.UTM_Term__c;
                inq.Bathrooms_max__c = String.isNotBlank(lead.Bathrooms__c) ? Decimal.valueOf(lead.Bathrooms__c) : null;
                inq.Bedrooms_max__c = String.isNotBlank(lead.Bedrooms__c) ? Decimal.valueOf(lead.Bedrooms__c) : null;
                inq.Listing_Type__c = lead.Listing_Type__c;
                inq.Property_Propertyfinder__c = lead.Property_City__c;
                inq.Contact__c = lead.ConvertedContactId;
                inq.Project__r = new Project__c(Name = lead.Project_Name__c);
                inq.Community_Propertyfinder__c = lead.Community__c;
                inq.B2B_Buyers_Full_Name__c = lead.Name;
                inq.B2B_Buyers_Email__c = lead.Email;
                inq.B2B_Buyers_Mobile__c = lead.MobilePhone;
                inq.Property_Type__c = lead.Property_Type__c;
                inq.Website_Project_Id__c = lead.Website_Project_Id__c;
                inq.SIR_Listing_ID__c = lead.SIR_Listing_ID__c;
                inq.Preferred_Contact_Method__c = lead.Preferred_Contact_Method__c;

                if (lead.Price_Min__c != null) inq.Price_max__c = lead.Price_Min__c;
                if (lead.Price_Max__c != null) inq.Price_min__c = lead.Price_Max__c;

                if (leadToListingMap.containsKey(lead.Id)) {
                    inq.Initial_Inquiry_Listing__c = leadToListingMap.get(lead.Id).Id;
                    if (String.isBlank(lead.Listing_Type__c)) {
                        inq.Listing_Type__c = leadToListingMap.get(lead.Id).Listing_Type__c;
                    }
                }

                if (leadToProjectMap.containsKey(lead.Id)) {
                    inq.Project__c = leadToProjectMap.get(lead.Id).Id;
                }

                if (lead.Listing_Type__c == 'Sale') {
                    inq.RecordTypeId = recordTypeMap.get('Sale').Id;
                    inq.Inquiry_Type__c = 'Buyer';
                } else if (lead.Listing_Type__c == 'Rent') {
                    inq.RecordTypeId = recordTypeMap.get('Rent').Id;
                    inq.Inquiry_Type__c = 'Tenant';
                }

                if (String.isNotBlank(lead.Form_Name__c) && lead.Form_Name__c.contains('Project')) {
                    Project__c proj = leadToProjectMap.get(lead.Id);
                    if (proj != null && !proj.Name.contains('Red Sea')) {
                        inq.RecordTypeId = recordTypeMap.get('Exclusive Project').Id;
                        inq.X3rd_Party_Agency_Client__c = lead.ConvertedContactId;
                        inq.Sharing_Rule__c = 'Internal Brokerage';
                        inq.Inquiry_Type__c = 'Buyer';
                        inq.Transaction_Type__c = 'New Developments - Exclusive Projects';
                    }
                }

                String region = lead.Form_Region__c;

                if (inq.Sharing_Rule__c == null) {
                    inq.Sharing_Rule__c = (region == 'Saudi Arabia' && leadToProjectMap.get(lead.Id)?.Name?.contains('Red Sea')) ?
                        'Red Sea Global' : 'Saudi Arabia Sotheby\'s International Realty';
                }

                inq.CurrencyIsoCode = 'SAR';

                /*if (String.isBlank(lead.Reference_ID__c) && mapRegionToUser.containsKey(region)) {
                    inq.OwnerId = mapRegionToUser.get(region).User_ID__c;
                }*/

                lstInquiries.add(inq);
            }

            insert lstInquiries;
            System.debug('Inserted Inquiries: ' + lstInquiries.size());

        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage() + ' on line ' + e.getLineNumber());
        }
    }

    global void finish(Database.BatchableContext BC) {
        System.debug('Batch processing for Batch_CreateInquiries_FromLead is complete.');
    }
}