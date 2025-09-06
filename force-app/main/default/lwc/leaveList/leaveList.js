import { LightningElement, api, wire ,track } from 'lwc';
import { getRelatedListRecords, getRelatedListCount } from 'lightning/uiRelatedListApi';
import LEAVE_OBJECT from "@salesforce/schema/Leave_Request__c";
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
const COLUMNS = [
    {
        label: 'Name',
        fieldName: 'recordLink', // URL field
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Name' }, // Displayed text
            target: '_blank'
        }
    },
    { label: 'From', fieldName: 'From_Date__c', type: 'date' },
    { label: 'TO', fieldName: 'To_Date__c', type: 'date' },
    { label: 'Status', fieldName: 'Status__c', type: 'text' },
];

export default class LeaveList extends LightningElement {
    @api recordId;
    columns = COLUMNS;
    @track isModel=false;
    relatedListRecords = [];
    relatedListCount = 0;
    leaveObject = LEAVE_OBJECT;
    wiredRecordsResult;

    connectedCallback() {
        console.log('Check recordId present: ' + this.recordId);
    }

    @wire(getRelatedListRecords, {
        parentRecordId: '$recordId',
        relatedListId: 'Leave_Request__r',
        fields: [
            'Leave_Request__c.Name',
            'Leave_Request__c.From_Date__c',
            'Leave_Request__c.To_Date__c',
            'Leave_Request__c.Status__c'
        ]
    })
    wiredRecords(result) {
        this.wiredRecordsResult = result;
        const { data, error } = result;

        if (data) {
            console.log('Fetched Related List Records:', JSON.stringify(data, null, 2));

            this.relatedListRecords = data.records.map(record => ({
                Id: record.id,
                Name: record.fields?.Name?.value || 'No Name',
                From_Date__c: record.fields?.From_Date__c?.value || 'N/A',
                To_Date__c: record.fields?.To_Date__c?.value || 'N/A',
                Status__c: record.fields?.Status__c?.value || 'N/A',
                recordLink: '/' + record.id // Create clickable link
            }));

            this.error = undefined;
        } else if (error) {
            console.error('Error fetching related list records:', JSON.stringify(error));
            this.error = error;
            this.relatedListRecords = [];
        }
    }

    @wire(getRelatedListCount, {
        parentRecordId: '$recordId',
        relatedListId: 'Leave_Request__r'
    })
    wiredRecordCount({ data, error }) {
        if (data) {
            console.log('Record Count:', data.count);
            this.relatedListCount = data.count;
        } else if (error) {
            console.error('Error fetching related list count:', JSON.stringify(error));
            this.relatedListCount = 0;
        }
    }
    openModel(){
        this.isModel=true;
    }
    closeModal(){
        this.isModel=false;
    }
    
    async CreateLeave() {
        this.showToast('Success', `Leave Request  is created successfully`, 'success');
        this.closeModal();

        // ✅ Refresh the related list records after creation
        await refreshApex(this.wiredRecordsResult);
    }
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }



}