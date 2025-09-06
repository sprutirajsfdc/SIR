/**
 * @description This handler class is responsible for tracking changes made to Contact fields.
 * It creates custom `Field_History_Tracking__c` records to log changes, providing
 * an audit trail beyond standard Salesforce field history tracking, which can be
 * particularly useful for specific fields or custom reporting requirements.
 *
 * @author Your Name / Team Name (Optional)
 * @date June 4, 2025 (or actual date)
 */
/** PLEASE DO NOT CHANGE THE CODE WITH OUT INFORMED OR NECESSARY APPROVAL **/
public class ContactFieldTracking {

    /**
     * @description Tracks changes between old and new versions of Contact records.
     * This method iterates through updated Contacts, compares field values
     * between the old and new versions, and creates `Field_History_Tracking__c`
     * records for any fields that have changed.
     *
     * @param newList A list of the new versions of Contact records (from Trigger.new).
     * @param oldList A list of the old versions of Contact records (from Trigger.old).
     * The records in `newList` and `oldList` correspond by index.
     */
    public static void trackChanges(List<Contact> newList, List<Contact> oldList) {
        // List to store the custom history tracking records before DML insert
        List<Field_History_Tracking__c> historyRecords = new List<Field_History_Tracking__c>();

        // Define a set of field API names to ignore when tracking changes.
        // These are typically system fields whose changes are either not relevant
        // for custom tracking or are automatically managed by Salesforce.
        Set<String> ignoredFields = new Set<String>{
            'Id',               // Record ID
            'LastModifiedDate', // System field: last modified date
            'SystemModstamp',   // System field: date and time of the last modification (internal)
            'CreatedDate',      // System field: date and time of creation
            'CreatedById',      // System field: user who created the record
            'LastModifiedById', // System field: user who last modified the record
            'IsDeleted',        // System field: indicates if the record is in the Recycle Bin
            'MasterRecordId',   // System field: for merged records
            'OwnerId'           // Often tracked separately or by standard history for object ownership changes
            // Add any other specific fields you do NOT want to track (e.g., specific formula fields, or roll-up summaries)
        };

        // Iterate through the updated Contact records.
        // The index `i` is used to match the new record with its corresponding old record.
        for (Integer i = 0; i < newList.size(); i++) {
            Contact oldRec = oldList[i]; // Get the old version of the Contact
            Contact newRec = newList[i]; // Get the new version of the Contact

            // Using getPopulatedFieldsAsMap() provides a map of all fields that
            // were part of the DML operation (i.e., that had a value explicitly set).
            // This ensures we only iterate over fields that might have changed.
            Map<String, Object> newMap = newRec.getPopulatedFieldsAsMap();

            // Iterate over each field present in the new record's populated fields map
            for (String fieldName : newMap.keySet()) {
                // Skip fields that are in our ignore list
                if (ignoredFields.contains(fieldName)) {
                    continue;
                }

                // Retrieve the old and new values for the current field
                Object oldValue = oldRec.get(fieldName);
                Object newValue = newRec.get(fieldName);

                // Compare old and new values to determine if a change occurred:
                // 1. Field was previously null and now has a value.
                // 2. Field previously had a value and is now null.
                // 3. Both old and new values exist, and they are different.
                if ((oldValue == null && newValue != null) ||
                    (oldValue != null && newValue == null) ||
                    (oldValue != null && newValue != null && !oldValue.equals(newValue))) {

                    // A change has been detected for this field.
                    // Create a new Field_History_Tracking__c record to log it.
                    historyRecords.add(new Field_History_Tracking__c(
                        Contact__c = newRec.Id,                                   // Link to the Contact record
                        Field_Name__c = fieldName,                                // Name of the field that changed
                        ObjectName__c = 'Contact',                                // Name of the object being tracked
                        Old_Value__c = oldValue != null ? String.valueOf(oldValue) : 'null', // Store old value as string (or 'null')
                        New_Value__c = newValue != null ? String.valueOf(newValue) : 'null'  // Store new value as string (or 'null')
                    ));
                    System.debug('ContactFieldTracking: Change detected for Contact ID ' + newRec.Id +
                                 ' - Field: ' + fieldName +
                                 ', Old: ' + (oldValue != null ? String.valueOf(oldValue) : 'null') +
                                 ', New: ' + (newValue != null ? String.valueOf(newValue) : 'null'));
                }
            }
        }

        // Perform DML insert operation only if there are history records to create.
        // This is a bulk operation to avoid hitting governor limits.
        if (!historyRecords.isEmpty()) {
            try {
                insert historyRecords; // Insert all collected history records
                System.debug('ContactFieldTracking: Successfully inserted ' + historyRecords.size() + ' field history tracking records.');
            } catch (DmlException e) {
                // Log any DML exceptions that occur during the insert of history records.
                // This is where "Invalid parameter value" or other DML errors would appear.
                System.debug(LoggingLevel.ERROR, 'ContactFieldTracking: Error inserting Field_History_Tracking__c records: ' + e.getMessage());
                System.debug(LoggingLevel.ERROR, 'ContactFieldTracking: Stack Trace: ' + e.getStackTraceString());
                // Consider adding more robust error handling here, such as:
                // - Adding a custom error to the original Contact record if it was a before trigger (not applicable here directly)
                // - Sending an email notification to administrators
                // - Logging to a custom error object
            }
        } else {
            System.debug('ContactFieldTracking: No changes detected, no history records inserted.');
        }
    }
}