import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

const FIELDS = ['Call_Details__c.Name'];

export default class CallDetailHeader extends LightningElement {
    @api recordId;
    callName;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ error, data }) {
        if (data) {
            this.callName = data.fields.Name.value;
        } else {
            this.callName = 'Loading...';
        }
    }
}