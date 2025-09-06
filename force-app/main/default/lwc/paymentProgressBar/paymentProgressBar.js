import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

// Define all fields to be fetched
const FIELDS = [
    'Payment_Structure__c.Paid_Amount_Percent__c',
    'Payment_Structure__c.Pending_Amount_Percent__c',
    'Payment_Structure__c.Total_Payable_Amount__c',
    'Payment_Structure__c.Payment_Received_Amount__c',
    'Payment_Structure__c.Payment_Pending_Amount__c'
];
export default class PaymentProgressBar extends LightningElement {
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
            this.paidPercentage = data.fields.Paid_Amount_Percent__c?.value || 0;
            this.pendingPercentage = data.fields.Pending_Amount_Percent__c?.value || 0;
            this.totalAmount = data.fields.Total_Payable_Amount__c?.value || 0;
            this.receivedAmount = data.fields.Payment_Received_Amount__c?.value || 0;
            this.pendingAmount = data.fields.Payment_Pending_Amount__c?.value || 0;
        } else if (error) {
            console.error('Error fetching record:', error);
        }
    }
}