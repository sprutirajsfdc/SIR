import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

const FIELDS = ['Contact.Name', 'Contact.DoNotCall'];
export default class DoNotCallWarning extends LightningElement {
@api recordId; // expects Contact Id
    contactName;
    showWarning = false;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredContact({ error, data }) {
        if (data) {
            this.contactName = data.fields.Name.value;
            this.showWarning = data.fields.DoNotCall.value === true;
        } else if (error) {
            console.error('Error loading contact:', error);
        }
    }
}