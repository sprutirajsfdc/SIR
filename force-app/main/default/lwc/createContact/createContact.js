import { LightningElement, wire, track,api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import CONTACT_OBJECT from '@salesforce/schema/Contact';
import findDuplicates from '@salesforce/apex/ContactDuplicateChecker.findDuplicates';

export default class CreateContact extends NavigationMixin(LightningElement) {
    recordTypeId;
    selectedRecordTypeName;
   @api recordId
    @track duplicateContact = null;
    @track countryCode = '';
    @track mobileNumber = '';
    @track mobileError = '';

    connectedCallback() {
        const urlParams = new URLSearchParams(window.location.search);
        this.recordTypeId = urlParams.get('recordTypeId');
    }

    @wire(getObjectInfo, { objectApiName: CONTACT_OBJECT })
    handleObjectInfo({ data, error }) {
        if (data && this.recordTypeId) {
            const rtInfo = data.recordTypeInfos[this.recordTypeId];
            if (rtInfo) {
                this.selectedRecordTypeName = rtInfo.name;
            }
        } else if (error) {
            console.error('Error fetching record type info', error);
        }
    }

    handleCountryCodePicklistChange(event) {
        this.countryCode = event.target.value.trim();
        this.clearMobileError();
    }

    handlePhoneChange(event) {
        const input = event.target.value.trim();
        this.mobileNumber = input;
        this.clearMobileError();

        // Reject non-numeric values
        if (!/^\d+$/.test(input)) {
            this.mobileError = 'Mobile number should contain only digits.';
            return;
        }

        // Prevent duplicate country code
        const numericCountryCode = this.countryCode.replace('+', '');
        if (numericCountryCode && input.startsWith(numericCountryCode)) {
            this.mobileError = `Don't include the country code in the mobile number. It’s already selected as ${this.countryCode}`;
        }
    }

    clearMobileError() {
        this.mobileError = '';
    }

    handleSubmit(event) {
        event.preventDefault();
        this.duplicateContact = null;
        this.clearMobileError();

        const fields = event.detail.fields;
        const mobile = this.mobileNumber || '';
        const email = fields.Email || '';
        const phone = fields.Phone || '';

        // Basic mobile validations
        if (!mobile && !email) {
            this.showToast('Validation Error', 'Please provide at least a Mobile Phone or Email.', 'error');
            return;
        }

        if (!/^\d+$/.test(mobile)) {
            this.mobileError = 'Mobile number must be digits only.';
            this.showToast('Validation Error', this.mobileError, 'error');
            return;
        }

        const numericCountryCode = this.countryCode.replace('+', '');
        if (numericCountryCode && mobile.startsWith(numericCountryCode)) {
            this.mobileError = `Don't include the country code in the mobile number. Already selected: ${this.countryCode}`;
            this.showToast('Validation Error', this.mobileError, 'error');
            return;
        }

        // Assign values to fields for submission
        fields.Country_Code__c = this.countryCode;
        fields.MobilePhone = this.mobileNumber;

        findDuplicates({ phone, mobilePhone: mobile, email })
            .then(duplicates => {
                if (duplicates && duplicates.length > 0) {
                    const duplicate = duplicates[0];
                    this.duplicateContact = duplicate.contact;

                    let message = `A duplicate was found based on ${duplicate.matchField}.`;
                    if (duplicate.contact?.Name) {
                        message += ` Name: ${duplicate.contact.Name}`;
                    }

                    this.showToast('Duplicate Detected', message, 'warning');
                    return;
                }

                // Submit form if no duplicates
                this.template.querySelector('lightning-record-edit-form').submit(fields);
            })
            .catch(error => {
                this.showToast('Error', error.body?.message || error.message, 'error');
            });
    }

    handleSuccess(event) {
        const contactId = event.detail.id;

        this.showToast('Success', 'Contact created successfully!', 'success');

        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: contactId,
                objectApiName: 'Contact',
                actionName: 'view'
            }
        });
    }

    handleCancel() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Contact',
                actionName: 'home'
            }
        });
    }

    handleDuplicateClick(event) {
        const contactId = event.target.dataset.id;
        if (contactId) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: contactId,
                    objectApiName: 'Contact',
                    actionName: 'view'
                }
            });
        } else {
            console.error('No contact ID found for navigation.');
        }
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({ title, message, variant })
        );
    }
}