import { LightningElement, api, track } from 'lwc';
import getFilteredListings from '@salesforce/apex/InquiryMatchController.getFilteredListings';
export default class InquiryMatch extends LightningElement {
@api recordId;
    @track listings = [];

    columns = [
        {
            label: 'Thumbnail',
            fieldName: 'thumbnailUrl',
            type: 'image',
            typeAttributes: { width: 100, height: 80 }
        },
        { label: 'Title', fieldName: 'title', type: 'text' },
        { label: 'Address', fieldName: 'address', type: 'text' },
        { label: 'Price', fieldName: 'price', type: 'currency' },
        { label: 'Bedrooms', fieldName: 'bedrooms', type: 'number' },
        { label: 'Bathrooms', fieldName: 'bathrooms', type: 'number' },
        { label: 'Status', fieldName: 'status', type: 'text' }
    ];

    connectedCallback() {
        this.fetchListings();
    }

    fetchListings() {
        getFilteredListings({ inquiryId: this.recordId })
            .then(result => {
                this.listings = result;
            })
            .catch(error => {
                console.error('Error fetching listings:', error);
            });
    }
}