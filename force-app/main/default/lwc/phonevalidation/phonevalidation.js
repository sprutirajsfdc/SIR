import { LightningElement, api, wire } from 'lwc';
import { updateRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
import validatePhoneNumber from '@salesforce/apex/PhoneNumberValidationService.validatePhoneNumber';

const FIELDS = ['Contact.Mobile_Number__c'];

export default class Phonevalidation extends LightningElement {
    @api recordId; // Contact Id
    phoneNumber = '';
    validationResponse = null;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredContact({ error, data }) {
        if (data) {
            this.phoneNumber = data.fields.Mobile_Number__c.value;
        } else if (error) {
            this.showToast('Error', 'Failed to load contact Mobile', 'error');
        }
    }

    handlePhoneChange(event) {
        this.phoneNumber = event.target.value;
    }

     validateNumber() {
        validatePhoneNumber({ phoneNumber: this.phoneNumber, contactId: this.recordId })
            .then((result) => {
                this.validationResponse = JSON.parse(result);

                if (this.validationResponse.valid) {
                    this.showToast('Success', 'Valid number. Validation record created.', 'success');
                } else {
                    this.showToast('Warning', 'Invalid number. Validation record still created.', 'warning');
                }
            })
            .catch((error) => {
                this.showToast('Error', 'Validation failed: ' + (error.body?.message || error.message), 'error');
            });
    }

    updateContactPhoneIfValid(response) {
        if (!response.valid || !response.number) return;

        const fields = {
            Id: this.recordId,
            Mobile_Number__c: response.number
        };

        updateRecord({ fields })
            .then(() => {
                this.showToast('Success', 'Contact MobilePhone updated successfully', 'success');
            })
            .catch((error) => {
                this.showToast('Error updating contact', error.body?.message || error.message, 'error');
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant,
            })
        );
    }
}