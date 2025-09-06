import { LightningElement, api, wire } from 'lwc';
import getSimilarListings from '@salesforce/apex/SimilarListingsController.getSimilarListings';
import { NavigationMixin } from 'lightning/navigation';

export default class SimilarListing extends NavigationMixin(LightningElement) {
    @api recordId;
    listings = [];
    error;

    @wire(getSimilarListings, { listingId: '$recordId' })
    wiredListings({ error, data }) {
        if (data) {
            this.listings = data.map(item => ({
                Id: item.Id,
                Name: item.Name,
                CommunityName: item.CommunityName || 'N/A',
                Price: this.formatPrice(item.ListingPrice),
                thumbnailUrl: item.ThumbnailUrl || '/resource/default_thumbnail',
                listingType: item.listingType || 'N/A',
                autoId: item.autoId || 'N/A'
            }));
            this.error = undefined;
        } else if (error) {
            this.error = 'Error loading similar listings.';
            this.listings = [];
        }
    }

    formatPrice(value) {
        if (value == null || isNaN(value)) return 'N/A';
        return `SAR ${Number(value).toLocaleString('en-IN', {
            minimumFractionDigits: 2,
            maximumFractionDigits: 2
        })}`;
    }

    navigateToListing(event) {
        const recordId = event.currentTarget.dataset.id;
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: recordId,
                objectApiName: 'Listing__c',
                actionName: 'view'
            }
        });
    }
}