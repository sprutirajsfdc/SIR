global class Scheduled_Batch_CreateInquiries_FromLead implements Schedulable {
    global void execute(SchedulableContext SC) {
        Batch_CreateInquiries_FromLead batch = new Batch_CreateInquiries_FromLead();
        Database.executeBatch(batch, 200); // Adjust batch size if needed
    }
}