import { LightningElement, api, wire, track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { NavigationMixin } from 'lightning/navigation';
import getPropertyMedia from '@salesforce/apex/propertycarosual.getPropertyMedia';

const INQUIRY_FIELDS = ['Inquiry__c.Initial_Inquiry_Listing__c'];
const LISTING_FIELDS = [
    'Listing__c.Name',
    'Listing__c.os_ListingPrice_pb__c',
    'Listing__c.Property_Type__c',
    'Listing__c.Status__c',
    'Listing__c.Owner.Name',
    'Listing__c.os_ListingAgentName__c',
    'Listing__c.Auto_Generated_broker_reference_ID__c',
    'Listing__c.Sub_Community__c',
     'Listing__c.Sub_Community__r.Name',  
     'Listing__c.Community__c',
      'Listing__c.Community__r.Name', 
      'Listing__c.Bedrooms__c',
    'Listing__c.Bathrooms__c'
];

export default class InquiryListing extends NavigationMixin(LightningElement) {
    @api recordId;
    listingId;
    @track listingData = { images: [] };
    currentImageIndex = 0;

     @wire(getRecord, { recordId: '$recordId', fields: INQUIRY_FIELDS })
    wiredInquiry({ error, data }) {
        if (data) {
            this.listingId = data.fields.Initial_Inquiry_Listing__c?.value || null;
        } else if (error) {
            console.error('Error loading inquiry:', error);
        }
    }

   @wire(getRecord, { recordId: '$listingId', fields: LISTING_FIELDS })
    wiredListing({ error, data }) {
        if (error) {
            console.error('Error loading listing:', error);
            return;
        }

        if (!data || !data.fields) {
            return; // Prevent null error
        }

        const fields = data.fields;

        this.listingData = {
            ...this.listingData,
            name: fields.Name?.value,
            price: fields.os_ListingPrice_pb__c?.value,
            propertyType: fields.Property_Type__c?.value,
            status: fields.Status__c?.value,
            ownerName: fields.Owner?.displayValue || fields.Owner?.value?.fields?.Name?.value,
            agentName: fields.os_ListingAgentName__c?.value,
            brokerRefId: fields.Auto_Generated_broker_reference_ID__c?.value || '',
            subCommunityId: fields.Sub_Community__c?.value || '',
            subCommunityName: fields.Sub_Community__r?.value?.fields?.Name?.value || '',
            communityId: fields.Community__c?.value || '',
            communityName: fields.Community__r?.value?.fields?.Name?.value || '',
            bedrooms: fields.Bedrooms__c?.value || 0,
            bathrooms: fields.Bathrooms__c?.value || 0
        };

        // Load media after listing data is available
        this.loadMedia();
    }


   // Make sure to pass the correct parameter name 'propertyId' to match Apex
async loadMedia() {
    if (!this.listingId) {
        this.listingData.images = [];
        return;
    }

    try {
        console.log('ListingId passed to Apex:', this.listingId);

        // Pass 'propertyId' because your Apex expects that parameter name
        const media = await getPropertyMedia({ propertyId: this.listingId });
        
        console.log('Media returned from Apex:', media);

        if (media && media.length > 0) {
            this.listingData.images = media.map(item => ({
                id: item.Id,
                url: item.Public_URL__c,
                alt: item.Name
            }));
            this.currentImageIndex = 0;
        } else {
            console.log('No media records found for listingId:', this.listingId);
            this.listingData.images = [];
        }
    } catch (error) {
        console.error('Error loading media:', error);
    }
}




    get currentImage() {
        return (this.listingData.images.length > 0)
            ? this.listingData.images[this.currentImageIndex]
            : { url: '', alt: 'No image available' };
    }

    prevImage() {
        if (this.listingData.images.length > 0) {
            this.currentImageIndex =
                (this.currentImageIndex - 1 + this.listingData.images.length) % this.listingData.images.length;
        }
    }

    nextImage() {
        if (this.listingData.images.length > 0) {
            this.currentImageIndex =
                (this.currentImageIndex + 1) % this.listingData.images.length;
        }
    }

    get statusClass() {
        return this.listingData.status === 'Published' ? 'status-published' : '';
    }

    navigateToListing() {
        if (this.listingId) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.listingId,
                    objectApiName: 'Listing__c',
                    actionName: 'view'
                }
            });
        }
    }
      get statusClass() {
    switch (this.listingData.status?.toLowerCase()) {
        case 'active':
            return 'status-active';
        case 'pending':
            return 'status-pending';
        case 'sold':
            return 'status-sold';
        default:
            return 'status-default';
    }
}
}