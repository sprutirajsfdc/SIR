import { LightningElement, api, track, wire } from 'lwc';
import updateStatusAndComment from '@salesforce/apex/StatusCommentController.updateStatusAndComment';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';

const FIELDS = [
    'Call_Detail__c.Status__c',
    'Call_Detail__c.Resolution_Comments__c'
];

export default class StatusAndComments extends LightningElement {
    @api recordId;
    @track status;
    @track comment;
    @track showSuccess = false;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ error, data }) {
        if (data) {
            this.status = getFieldValue(data, 'Call_Detail__c.Status__c');
            this.comment = getFieldValue(data, 'Call_Detail__c.Resolution_Comments__c');
        } else if (error) {
            console.error('Error loading fields', error);
        }
    }

    handleChange(event) {
        const field = event.target.name;
        if (field === 'status') this.status = event.target.value;
        if (field === 'comment') this.comment = event.target.value;
    }

    handleSave() {
        updateStatusAndComment({
            recordId: this.recordId,
            status: this.status,
            comment: this.comment
        })
        .then(() => {
            this.showSuccess = true;
            setTimeout(() => {
                this.showSuccess = false;
            }, 3000);
        })
        .catch(error => {
            console.error('Save failed:', error);
        });
    }

    get statusOptions() {
        return [
            { label: 'Open', value: 'Open' },
            { label: 'In Progress', value: 'In Progress' },
            { label: 'Resolved', value: 'Resolved' },
            { label: 'On Hold', value: 'On Hold' }
        ];
    }
}