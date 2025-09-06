global class PrimaryRefUpdaterScheduler implements Schedulable {
    
    global void execute(SchedulableContext sc) {
        Date sixMonthsAgo = Date.today().addMonths(-6);
        
        List<Listing__c> listingsToUpdate = [
            SELECT Id, Auto_Generated_broker_reference_ID__c, 
                   Primary_Reference_Number__c, Listing_Type__c
            FROM Listing__c
            WHERE CreatedDate <= :sixMonthsAgo
            AND LastModifiedDate <= :sixMonthsAgo
        ];

        for (Listing__c listing : listingsToUpdate) {
            listing.Primary_Reference_Number__c = generateNewReferenceNumber(
                listing.Auto_Generated_broker_reference_ID__c
            );
        }

        if (!listingsToUpdate.isEmpty()) {
            update listingsToUpdate;
        }
    }

    global static String generateNewReferenceNumber(String currentRef) {
        if (currentRef == null || currentRef.length() <= 5) {
            return currentRef;
        }
        
        try {
            String prefix = currentRef.substring(0, 5);
            String numberPart = currentRef.substring(5);
            Integer num = Integer.valueOf(numberPart) + 1;
            return prefix + String.valueOf(num).leftPad(4, '0');
        } catch (Exception e) {
            return currentRef;
        }
    }
}