import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';
import CONTACT_NAME from '@salesforce/schema/Contact.Name';
import PHONE_VERIFIED_FIELD from '@salesforce/schema/Contact.Phone_Verified__c';
import EMAIL_VERIFIED_FIELD from '@salesforce/schema/Contact.Email_Id_Verified__c';
import HIGH_PROFILE_FIELD from '@salesforce/schema/Contact.High_Profile_Client__c';

const FIELDS = [CONTACT_NAME, PHONE_VERIFIED_FIELD, EMAIL_VERIFIED_FIELD, HIGH_PROFILE_FIELD];

export default class ContactCard extends LightningElement {
    @api recordId; 
    contactName;
    phoneVerified;
    emailVerified;
    highProfile = false;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredContact({ error, data }) {
        if (data) {
            this.contactName = getFieldValue(data, CONTACT_NAME);
            this.phoneVerified = getFieldValue(data, PHONE_VERIFIED_FIELD) === 'valid';
            this.emailVerified = getFieldValue(data, EMAIL_VERIFIED_FIELD) === 'valid';
            this.highProfile = getFieldValue(data, HIGH_PROFILE_FIELD); 
        } else if (error) {
            console.error('Error fetching contact:', error);
        }
    }

    get isPhoneVerified() {
        return this.phoneVerified;
    }

    get isEmailVerified() {
        return this.emailVerified;
    }

    get showHighProfileIcon() {
        return this.highProfile;
    }
}