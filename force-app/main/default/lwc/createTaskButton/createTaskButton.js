import { LightningElement, api, track } from 'lwc';
import createTaskForContact from '@salesforce/apex/CreateTaskController.createTaskForContact';
import hasExistingAiTask from '@salesforce/apex/CreateTaskController.hasExistingAiTask';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class CreateTaskButton extends LightningElement {
  @api recordId; // Contact Id from Lightning record page

    @track showModal = false;
    @track subject = '';
    @track description = '';
    @track disableButton = false;

    connectedCallback() {
        this.checkIfTaskAlreadyExists();
    }

    checkIfTaskAlreadyExists() {
        hasExistingAiTask({ contactId: this.recordId })
            .then(result => {
                this.disableButton = result; // If task exists, hide the button
            })
            .catch(error => {
                console.error('Error checking task:', error);
                this.disableButton = false;
            });
    }

    openModal() {
        this.subject = 'Report to AI for this Contact'; // Optional default
        this.description = '';
        this.showModal = true;
    }

    closeModal() {
        this.showModal = false;
    }

    handleSubjectChange(event) {
        this.subject = event.target.value;
    }

    handleDescriptionChange(event) {
        this.description = event.target.value;
    }

    submitTask() {
        if (!this.subject || !this.description) {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Validation Error',
                message: 'Subject and comment are required.',
                variant: 'error'
            }));
            return;
        }

        createTaskForContact({
            contactId: this.recordId,
            subject: this.subject,
            description: this.description
        })
            .then(() => {
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Success',
                    message: 'Task created and assigned to AI Team.',
                    variant: 'success'
                }));
                this.showModal = false;
                this.disableButton = true; // Hide button after success
            })
            .catch(error => {
                console.error('Error creating task:', error);
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error',
                    message: error.body?.message || 'Task creation failed.',
                    variant: 'error'
                }));
            });
    }
}