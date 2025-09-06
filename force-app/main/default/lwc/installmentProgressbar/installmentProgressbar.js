import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

// Define all fields to be fetched
const FIELDS = [
    'Installment__c.Paid_Percent__c',
    'Installment__c.Pending_Percent__c',
    'Installment__c.Payable_Installment_Amount__c',
    'Installment__c.Received_Amout__c',
    'Installment__c.Pending_Amount__c'
];

export default class InstallmentProgressbar extends LightningElement {
    @api recordId; 
    paidPercentage = 0; 
    pendingPercentage = 0;
    totalAmount = 0;
    receivedAmount = 0;
    pendingAmount = 0;

    // Fetch all fields in a single @wire call
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ error, data }) {
        if (data) {
            this.paidPercentage = data.fields.Paid_Percent__c?.value || 0;
            this.pendingPercentage = data.fields.Pending_Percent__c?.value || 0;
            this.totalAmount = data.fields.Payable_Installment_Amount__c?.value || 0;
            this.receivedAmount = data.fields.Received_Amout__c?.value || 0;
            this.pendingAmount = data.fields.Pending_Amount__c?.value || 0;
        } else if (error) {
            console.error('Error fetching record:', error);
        }
    }
}