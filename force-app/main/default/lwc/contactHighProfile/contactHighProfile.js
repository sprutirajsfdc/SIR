import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

const FIELDS = ['Contact.High_Profile_Client__c'];

export default class ContactHighProfile extends LightningElement {
    @api recordId; 
    highProfile = false;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredContact({ error, data }) {
        if (data) {
            this.highProfile = data.fields.High_Profile_Client__c.value;
        } else if (error) {
            console.error('Error fetching contact:', error);
        }
    }
}