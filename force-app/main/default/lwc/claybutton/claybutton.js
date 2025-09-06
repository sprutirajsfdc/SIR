import { LightningElement, api, track, wire } from 'lwc';
import { getRecord, refreshApex } from 'lightning/uiRecordApi';
import sendContactToClay from '@salesforce/apex/ClayIntegrationController.sendContactToClay';
import sendRsgContactToClay from '@salesforce/apex/ClayIntegrationController.sendRsgContactToClay'; // ADD THIS

const FIELDS = [
    'Contact.Enriched_Information__c',
    'Contact.Clay_Enriched_Date__c',
    'Contact.Sharing_Rule__c'
];

export default class Claybutton extends LightningElement {
    @api recordId;
    @track message;
    @track isDisabled = false;
    @track isLoading = false;

    enrichedInfo = null;
    clayEnrichedDate = null;
    sharingRule = null;

    wiredContactResult;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredContact(result) {
        this.wiredContactResult = result;
        const { data, error } = result;
        if (data) {
            const fields = data.fields;
            this.enrichedInfo = fields.Enriched_Information__c.value;
            this.clayEnrichedDate = fields.Clay_Enriched_Date__c.value;
            this.sharingRule = fields.Sharing_Rule__c.value;
        } else if (error) {
            console.error('Error fetching contact:', error);
        }
    }

    get showRsgButton() {
        return (
            !this.enrichedInfo &&
            !this.clayEnrichedDate &&
            this.sharingRule === 'Red Sea Global'
        );
    }

    get showGeneralButton() {
        return (
            !this.enrichedInfo &&
            !this.clayEnrichedDate &&
            this.sharingRule !== 'Red Sea Global'
        );
    }

    // General button handler
    handleClick() {
        this.executeSend(sendContactToClay);
    }

    // RSG-specific button handler
    handleRsgClick() {
        this.executeSend(sendRsgContactToClay);
    }

    // Common send logic with different Apex method
    executeSend(method) {
        this.isDisabled = true;
        this.isLoading = true;

        method({ contactId: this.recordId })
            .then(() => {
                this.message = 'Contact sent to Clay successfully!';
                return refreshApex(this.wiredContactResult);
            })
            .then(() => {
                this.isLoading = false;
            })
            .catch(error => {
                this.message = 'Error: ' + (error.body?.message || error.message);
                this.isDisabled = false;
                this.isLoading = false;
            });
    }
}