import { LightningElement, api, wire, track } from 'lwc';
import { getRecord, updateRecord } from 'lightning/uiRecordApi';
import PHONE_VERIFIED from '@salesforce/schema/Contact.Phone_Verified__c';
import EMAIL_VERIFIED from '@salesforce/schema/Contact.Email_Id_Verified__c';
import ID_FIELD from '@salesforce/schema/Contact.Id';

const CONTACT_FIELDS = [PHONE_VERIFIED, EMAIL_VERIFIED];

export default class InquiryContactVerification extends LightningElement {
  @api recordId; // Inquiry__c record Id
  @track contactId;
  @track phoneVerified;
  @track emailVerified;
  @track error;
  @track successMessage;

  yesNoOptions = [
    { label: 'valid', value: 'valid' },
    { label: 'Invalid', value: 'Invalid' }
  ];

  // Step 1: Get Inquiry record and determine Contact
  @wire(getRecord, { recordId: '$recordId', fields: ['Inquiry__c.Contact__c', 'Inquiry__c.B2B_Agent__c', 'Inquiry__c.X3rd_Party_Agency_Clients__c'] })
  wiredInquiry({ error, data }) {
    if (data) {
      this.contactId =
        data.fields.Contact__c.value ||
        data.fields.B2B_Agent__c.value ||
        data.fields.X3rd_Party_Agency_Clients__c.value;

      this.error = null;
    } else if (error) {
      this.error = 'Error loading Inquiry: ' + error.body.message;
    }
  }

  // Step 2: Get Contact record (only if contactId is available)
  @wire(getRecord, { recordId: '$contactId', fields: CONTACT_FIELDS })
  wiredContact({ error, data }) {
    if (data) {
      this.phoneVerified = data.fields.Phone_Verified__c.value;
      this.emailVerified = data.fields.Email_Id_Verified__c.value;
      this.error = null;
    } else if (error) {
      this.error = 'Error loading Contact: ' + error.body.message;
    }
  }

  handlePhoneChange(e) {
    this.phoneVerified = e.detail.value;
    this.successMessage = null;
  }

  handleEmailChange(e) {
    this.emailVerified = e.detail.value;
    this.successMessage = null;
  }

  get isUpdateDisabled() {
    return !(this.phoneVerified && this.emailVerified);
  }

  updateVerification() {
    const fields = {};
    fields[ID_FIELD.fieldApiName] = this.contactId;
    fields[PHONE_VERIFIED.fieldApiName] = this.phoneVerified;
    fields[EMAIL_VERIFIED.fieldApiName] = this.emailVerified;

    updateRecord({ fields })
      .then(() => {
        this.successMessage = 'Verification updated successfully.';
        this.error = null;
      })
      .catch(err => {
        this.error = 'Update failed: ' + err.body.message;
        this.successMessage = null;
      });
  }
}