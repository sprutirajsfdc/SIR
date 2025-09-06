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
    { label: 'Sequence Number', fieldName: 'Doc_Sequence_number__c', type: 'Number' },
    { label: 'Type of Document', fieldName: 'Type_of_Document__c', type: 'Text' },
    {
        label: 'Url',
        fieldName: 'Public_Url__c',
        type: 'url',
        typeAttributes: {
            label: 'View', // Or use { fieldName: 'Name' } if you want to reuse the document name
            target: '_blank'
        }
    }
];

export default class ClosingRelatedDocList extends LightningElement {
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
        relatedListId: 'Closing_Document__r',
        fields: [
            'Closing_Document__c.Name',
            'Closing_Document__c.Doc_Sequence_number__c',
            'Closing_Document__c.Type_of_Document__c',
            'Closing_Document__c.Public_Url__c'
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
                Doc_Sequence_number__c: record.fields?.Doc_Sequence_number__c?.value || '-',
                Type_of_Document__c: record.fields?.Type_of_Document__c?.value || '-',
                Public_Url__c: record.fields?.Public_Url__c?.value || '-',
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
        relatedListId: 'Closing_Document__r'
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
    
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title: title,
            message: message,
            variant: variant
        }));
    }



}