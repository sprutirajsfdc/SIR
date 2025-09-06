import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { getRelatedListRecords } from 'lightning/uiRelatedListApi';
import getInquiriesForListing from '@salesforce/apex/InquiryListforAgent.getInquiriesForListing';
// Fields to fetch
const LISTING_FIELDS = ['Agent_Assignment__c.Assigned_Listing__c'];

const COLUMNS = [
    {
        label: 'Name',
        fieldName: 'recordLink',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Name' },
            target: '_blank'
        }
    },
    { label: 'Inquiry No', fieldName: 'Inquiry_Number__c' },
    { label: 'Type Of Inquiry', fieldName: 'Type_of_Inquiry__c', type: 'text' },
    { label: 'Lead Source', fieldName: 'Lead_Source__c', type: 'text' },
    { label: 'Region', fieldName: 'Region__c', type: 'text' },
    { label: 'Status', fieldName: 'Status__c', type: 'text' },
    { label: 'Listing Type', fieldName: 'Listing_Type__c', type: 'text' },
];

export default class InquiryRelatedList extends LightningElement {
    @api recordId;
    ListingRecordId;
    columns = COLUMNS;
    error;

    RentrelatedListRecords = [];
    SellrelatedListRecords = [];

    @wire(getRecord, { recordId: '$recordId', fields: LISTING_FIELDS })
    async wiredRecord({ error, data }) {
        if (data) {
            this.ListingRecordId = data.fields.Assigned_Listing__c?.value;
            console.log('recordId:', this.recordId);
            console.log('ListingRecordId:', this.ListingRecordId);

            if (this.ListingRecordId) {
                await this.loadInquiries(this.ListingRecordId);
            }
        } else if (error) {
            console.error('Error fetching record:', error);
        }
    }

    async loadInquiries(listingId) {
        try {
            const result = await getInquiriesForListing({ listingId });
            console.log('Fetched inquiries:', result);

            const allRecords = result.map(record => ({
                Id: record.Id,
                Name: record.Name || 'No Name',
                Inquiry_Number__c: record.Inquiry_Number__c || 'N/A',
                Type_of_Inquiry__c: record.Type_of_Inquiry__c || 'N/A',
                Lead_Source__c: record.Lead_Source__c || 'N/A',
                Region__c: record.Region__c || 'N/A',
                Status__c: record.Status__c || 'N/A',
                Listing_Type__c: record.Listing_Type__c || 'N/A',
                recordLink: '/' + record.Id
            }));

            this.RentrelatedListRecords = allRecords.filter(r => r.Listing_Type__c === 'Rent');
            this.SellrelatedListRecords = allRecords.filter(r => r.Listing_Type__c === 'Sell');

        } catch (error) {
            console.error('Error fetching inquiries:', error);
            this.error = error;
            this.RentrelatedListRecords = [];
            this.SellrelatedListRecords = [];
        }
    }

}