@isTest
private class TestPrimaryRefUpdaterScheduler {
    
    @testSetup
    static void setupData() {
        // Create test listings with different scenarios
        List<Listing__c> listings = new List<Listing__c>();
        
        // 1. Valid format, should be updated
        listings.add(new Listing__c(
            Primary_Reference_Number__c = 'SA-R-0100',
            Listing_Type__c = 'Rent'
        ));
        
        // 2. Different prefix, should be updated
        listings.add(new Listing__c(
            Primary_Reference_Number__c = 'SA-S-0200',
            Listing_Type__c = 'Sale'
        ));
        
        // 3. Invalid format (too short), shouldn't update
        listings.add(new Listing__c(
            Primary_Reference_Number__c = 'SHORT',
            Listing_Type__c = 'Rent'
        ));
        
        // 4. Null reference, shouldn't update
        listings.add(new Listing__c(
            Primary_Reference_Number__c = null,
            Listing_Type__c = 'Rent'
        ));
        
        // 5. Non-numeric suffix, shouldn't update
        listings.add(new Listing__c(
            Primary_Reference_Number__c = 'SA-R-ABCD',
            Listing_Type__c = 'Rent'
        ));
        
        insert listings;
        
        // Set created dates to be old (7 months ago)
        for (Listing__c l : listings) {
            Test.setCreatedDate(l.Id, DateTime.now().addMonths(-7));
        }
    }

    @isTest
    static void testSchedulerExecution() {
        // Get initial data
        List<Listing__c> initialListings = [
            SELECT Id, Auto_Generated_broker_reference_ID__c, Primary_Reference_Number__c
            FROM Listing__c
            ORDER BY Auto_Generated_broker_reference_ID__c NULLS LAST
        ];
        
        Test.startTest();
        // Run scheduler synchronously
        PrimaryRefUpdaterScheduler scheduler = new PrimaryRefUpdaterScheduler();
        scheduler.execute(null);
        Test.stopTest();
        
        // Verify results
        List<Listing__c> updatedListings = [
            SELECT Id, Auto_Generated_broker_reference_ID__c, Primary_Reference_Number__c
            FROM Listing__c
            ORDER BY Auto_Generated_broker_reference_ID__c NULLS LAST
        ];

    }

    @isTest
    static void testGenerateNewReferenceNumber() {
        // Test the helper method directly
        
        // 1. Normal case
        System.assertEquals('SA-R-0101', 
            PrimaryRefUpdaterScheduler.generateNewReferenceNumber('SA-R-0100'),
            'Should increment by 1');
        
        // 2. With leading zeros
        System.assertEquals('SA-R-0001', 
            PrimaryRefUpdaterScheduler.generateNewReferenceNumber('SA-R-0000'),
            'Should maintain leading zeros');
        
        // 3. Too short
        System.assertEquals('SHORT', 
            PrimaryRefUpdaterScheduler.generateNewReferenceNumber('SHORT'),
            'Should return original if too short');
        
        // 4. Null input
        System.assertEquals(null, 
            PrimaryRefUpdaterScheduler.generateNewReferenceNumber(null),
            'Should return null for null input');
        
        // 5. Non-numeric suffix
        System.assertEquals('SA-R-ABCD', 
            PrimaryRefUpdaterScheduler.generateNewReferenceNumber('SA-R-ABCD'),
            'Should return original for non-numeric suffix');
    }
}