@isTest
public class UnitFieldTrackingTest {

    @isTest
    static void testTrackChangesThroughTrigger() {
        // Create and insert a related Project
        Project__c pro = new Project__c(Name = 'test project');
        insert pro;

        // Insert initial Unit__c record
        Unit__c originalUnit = new Unit__c(
            Name = 'Test Unit',
            Project__c = pro.Id,
            Status__c = 'Available'
        );
        insert originalUnit;

        // Modify the record and update it (this will trigger the after update trigger)
        originalUnit.Status__c = 'Sold'; // Change to simulate a field update

        Test.startTest();
        update originalUnit; // 🔥 This triggers the UnitFieldTrigger
        Test.stopTest();

        // Assert that tracking records were created
        List<Field_History_Tracking__c> histories = [
            SELECT Id, Unit__c, Field_Name__c, Old_Value__c, New_Value__c
            FROM Field_History_Tracking__c
            WHERE Unit__c = :originalUnit.Id
        ];

        System.assert(histories.size() > 0, 'Tracking records should be created');
        System.assertEquals('Status__c', histories[0].Field_Name__c);
        System.assertEquals('Available', histories[0].Old_Value__c);
        System.assertEquals('Sold', histories[0].New_Value__c);
    }
}