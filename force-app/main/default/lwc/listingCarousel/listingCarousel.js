import { LightningElement, track, api, wire } from 'lwc';
import getListingDetailsWithMedia from '@salesforce/apex/PropertyListingmedia.getListingDetailsWithMedia';
import getTableFieldLabelAndAPI from '@salesforce/apex/PropertyListingmedia.getTableFieldLabelAndAPI';

export default class ListingCarousel extends LightningElement {
    @api recordId;

    @track columns = [];
    @track data = [];

    listing;
    media = [];
    error;
    currentIndex = 0;

    connectedCallback() {
        this.fetchMetadata();
    }

    // ----- Fetch Listing & Media -----
    @wire(getListingDetailsWithMedia, { listingId: '$recordId' })
    wiredListingData({ error, data }) {
        if (data) {
            console.log('✅ Listing:', JSON.stringify(data.listing));
            console.log('✅ Media:', JSON.stringify(data.media));

            this.listing = data.listing;
            this.media = data.media || [];
            this.currentIndex = 0;

            // Flatten listing data for datatable
            const flattened = {
                ...data.listing,
                OwnerName: data.listing?.Owner?.Name || '',
                CommunityName: data.listing?.Community__r?.Name || '',
                SubCommunityName: data.listing?.Sub_Community__r?.Name || '',
                recordUrl: '/' + data.listing.Id
            };

            this.data = [flattened]; // Must be an array
        } else if (error) {
            console.error('❌ Error loading listing:', error);
            this.error = error;
        }
    }

    // ----- Image Slider -----
    get currentImageUrl() {
        return this.media.length > 0 ? this.media[this.currentIndex].Public_URL__c : '';
    }

    previousImage() {
        if (this.media.length > 0) {
            this.currentIndex = (this.currentIndex - 1 + this.media.length) % this.media.length;
        }
    }

    nextImage() {
        if (this.media.length > 0) {
            this.currentIndex = (this.currentIndex + 1) % this.media.length;
        }
    }

    // ----- Fetch Dynamic Metadata for Columns -----
    fetchMetadata() {
        getTableFieldLabelAndAPI()
            .then(result => {
                const parsed = JSON.parse(result);
                console.log('🧾 Parsed columns metadata:', parsed);

                this.columns = parsed.map(field => {
                    if (field.apiName === 'OwnerId') {
                        return { label: 'Owner Name', fieldName: 'OwnerName', type: 'text' };
                    } else if (field.apiName === 'Community__c') {
                        return { label: 'Community', fieldName: 'CommunityName', type: 'text' };
                    } else if (field.apiName === 'Sub_Community__c') {
                        return { label: 'Sub Community', fieldName: 'SubCommunityName', type: 'text' };
                    } else if (field.apiName === 'Name') {
                        return {
                            label: field.label,
                            fieldName: 'recordUrl',
                            type: 'url',
                            typeAttributes: { label: { fieldName: 'Name' }, target: '_self' }
                        };
                    } else {
                        return {
                            label: field.label,
                            fieldName: field.apiName,
                            type: 'text'
                        };
                    }
                });
            })
            .catch(error => {
                console.error('❌ Error fetching metadata:', error);
            });
    }
}