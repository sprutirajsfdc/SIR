import { LightningElement, api, wire } from 'lwc';
import { getRecord, deleteRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import STATUS_FIELD from '@salesforce/schema/Contact.Status__c';

export default class ContactDelete extends LightningElement {
    @api recordId;
    status;
    showDeleteIcon = false;

    // Fetch Contact Status field
    @wire(getRecord, { recordId: '$recordId', fields: [STATUS_FIELD] })
    wiredContact({ error, data }) {
        if (data) {
            console.log('Fetched Contact Data:', JSON.stringify(data));

            // Ensure the field exists
            if (data.fields.Status__c && data.fields.Status__c.value) {
                this.status = data.fields.Status__c.value;
                console.log('Contact Status:', this.status);

                // Convert to lowercase to handle case variations
                this.showDeleteIcon = this.status.toLowerCase() === 'inactive';

                console.log('Show Delete Icon:', this.showDeleteIcon);
            } else {
                console.error('Status__c field is missing from the Contact record.');
            }
        } else if (error) {
            console.error('Error fetching contact:', JSON.stringify(error));
        }
    }

    // Handle Delete action
    handleDelete() {
        deleteRecord(this.recordId)
            .then(() => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Success',
                        message: 'Contact deleted successfully',
                        variant: 'success',
                    })
                );
            })
            .catch(error => {
                this.dispatchEvent(
                    new ShowToastEvent({
                        title: 'Error',
                        message: 'Error deleting contact: ' + error.body.message,
                        variant: 'error',
                    })
                );
            });
    }
}