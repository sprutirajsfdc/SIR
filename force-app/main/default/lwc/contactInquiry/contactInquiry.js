import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { NavigationMixin } from 'lightning/navigation';
const INQUIRY_FIELDS = ['Inquiry__c.Contact__c'];

const CONTACT_FIELDS = [
    'Contact.Name',
    'Contact.Profile_Picture__c',
    'Contact.Email',
    'Contact.Phone',
    'Contact.Lead_Source__c',
    'Contact.Mobile_Number__c', 
    'Contact.RecordType.Name'
];

export default class ContactInquiry extends NavigationMixin(LightningElement) {
 @api recordId;

    contactId;
    contactData = {};

    @wire(getRecord, { recordId: '$recordId', fields: INQUIRY_FIELDS })
    wiredInquiry({ error, data }) {
        if (data) {
            this.contactId = data.fields.Contact__c?.value;
        } else if (error) {
            console.error('Error fetching Inquiry record:', error);
        }
    }

    @wire(getRecord, { recordId: '$contactId', fields: CONTACT_FIELDS })
wiredContact({ error, data }) {
    if (data) {
        const fields = data.fields;
        this.contactData = {
            name: fields.Name.value,
            photoUrl: fields.Profile_Picture__c?.value,
            email: fields.Email?.value,
            phone: fields.Phone?.value,
            mobile: fields.Mobile_Number__c?.value,
            leadSource: fields.Lead_Source__c?.displayValue || fields.Lead_Source__c?.value,
            recordType: fields.RecordType?.displayValue || fields.RecordType?.value?.fields?.Name?.value
        };
    } else if (error) {
        console.error('Error fetching Contact record:', error);
    }
}

    navigateToContact() {
        if (this.contactId) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.contactId,
                    objectApiName: 'Contact',
                    actionName: 'view'
                }
            });
        }
    }
get telHref() {
    return this.contactData?.mobile ? `tel:${this.contactData.mobile}` : '';
}

get formattedPhone() {
    if (!this.contactData?.mobile) return '';
    return this.contactData.mobile; // Skip formatting if BT needs exact number
}



}