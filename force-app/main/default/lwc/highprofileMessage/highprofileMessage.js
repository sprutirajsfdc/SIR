import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

import CONTACT_FIELD from '@salesforce/schema/Inquiry__c.Contact__c';
import HIGH_PROFILE_FIELD from '@salesforce/schema/Contact.High_Profile_Client__c';

const INQUIRY_FIELDS = [CONTACT_FIELD];
const CONTACT_FIELDS = [HIGH_PROFILE_FIELD];

export default class HighProfileMessage extends LightningElement {
    @api recordId; // works for both Contact or Inquiry
    contactId;
    isHighProfile = false;
    marqueeMessage;

    get isContactRecord() {
        return this.recordId && this.recordId.startsWith('003');
    }

    // Main logic
    connectedCallback() {
        if (this.isContactRecord) {
            this.contactId = this.recordId;
        }
    }

    // If record is Inquiry__c, get its Contact__c
    @wire(getRecord, { recordId: '$recordId', fields: INQUIRY_FIELDS })
    wiredInquiry({ error, data }) {
        if (!this.isContactRecord && data) {
            this.contactId = data.fields.Contact__c.value;
        } else if (error) {
            console.error('Error loading inquiry:', error);
        }
    }

    // Get high profile value from Contact
    @wire(getRecord, { recordId: '$contactId', fields: CONTACT_FIELDS })
    wiredContact({ error, data }) {
        if (data) {
            this.isHighProfile = data.fields.High_Profile_Client__c.value;

            // Set the right marquee message
            if (this.isHighProfile) {
                this.marqueeMessage = this.isContactRecord
                    ? '⚠️ Attention: This is a High Profile Client. Please handle with care.'
                    : '⚠️ This is a High Profile Client Inquiry. Please handle with care.';
            }
        } else if (error) {
            console.error('Error loading contact:', error);
        }
    }
}