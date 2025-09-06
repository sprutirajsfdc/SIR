import { LightningElement, api, wire,track } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import getListingThumbnail from '@salesforce/apex/ListingFile.getListingThumbnail';
import getListingImages from '@salesforce/apex/ListingFile.getListingImages';
export default class ContentRequestForm extends LightningElement {
     @api recordId;

    @track listingId;
    @track listingData;
    @track thumbnailUrl;
    @track imageUrls = [];
    @track error;

    isModalOpen = false;
    previewImageUrl = null;

    connectedCallback() {
    console.log('Record Id:', this.recordId);
}


    // Step 1: Get the Content_Request_Form__c record to extract Listing__c Id
    @wire(getRecord, {
    recordId: '$recordId',
    fields: ['Content_Request_Form__c.Listing__c']
})
wiredContentRequest({ error, data }) {
    console.log('Wire result for Content_Request_Form__c:', { data, error });

    if (data) {
        try {
            const listingField = data.fields?.Listing__c;
            console.log('Listing__c field:', listingField);

            if (listingField && listingField.value) {
                this.listingId = listingField.value;
                this.error = null;
            } else {
                this.error = 'Listing__c field is missing or null on Content_Request_Form__c record.';
                console.error(this.error);
            }
        } catch (e) {
            this.error = 'Unexpected error when accessing Listing__c field.';
            console.error(this.error, e);
        }
    } else if (error) {
        this.error = 'Error fetching Content_Request_Form__c record.';
        console.error(this.error, error);
    }
}


    // Step 2: Get the Listing__c record using LDS
    @wire(getRecord, {
        recordId: '$listingId',
        fields: [
            'Listing__c.gsir_property_finder_title__c',
            'Listing__c.os_ListingPrice_pb__c',
            'Listing__c.Listing_Address__c',
            'Listing__c.Bedrooms__c',
            'Listing__c.Bathrooms__c',
            'Listing__c.Private_Amenities__c',
            'Listing__c.os_ListingAgentName__c'
        ]
    })
    wiredListing({ error, data }) {
        if (data) {
            console.log('Fetched Listing__c record:', data);

            if (data?.fields) {
                this.listingData = data;
                this.error = null;
                this.loadThumbnail(); // Now runs after listing data is ready
            } else {
                this.error = 'Listing data is malformed or not accessible.';
                console.error(this.error);
            }
        } else if (error) {
            this.error = 'Error fetching Listing__c record.';
            console.error(this.error, error);
        }
    }

    // Step 3: Use Apex to get thumbnail image
    loadThumbnail() {
        if (this.listingId) {
            getListingThumbnail({ listingId: this.listingId })
                .then((url) => {
                    console.log('Thumbnail URL:', url);
                    this.thumbnailUrl = url;
                })
                .catch((error) => {
                    this.error = 'Error fetching thumbnail image.';
                    console.error(this.error, error);
                });
        } else {
            this.error = 'Listing ID is not available to fetch thumbnail.';
            console.warn(this.error);
        }
    }
   openModal() {
        this.isModalOpen = true;
        getListingImages({ listingId: this.listingId })
            .then(urls => {
                this.imageUrls = urls;
            })
            .catch(err => {
                this.error = 'Failed to load images.';
                console.error(err);
            });
    }

    closeModal() {
        this.isModalOpen = false;
    }
     handleImageClick(event) {
        this.previewImageUrl = event.currentTarget.dataset.url;
    }

    closePreview() {
        this.previewImageUrl = null;
    }
    @api isModalOpen = false;
  @api imageUrls = [];
  @track currentIndex = 0;
  error;

  get currentImageUrl() {
    return this.imageUrls.length > 0 ? this.imageUrls[this.currentIndex] : '';
  }

  closeModal() {
    this.isModalOpen = false;
  }

  showNextImage() {
    if (this.imageUrls.length > 0) {
      this.currentIndex = (this.currentIndex + 1) % this.imageUrls.length;
    }
  }

  showPreviousImage() {
    if (this.imageUrls.length > 0) {
      this.currentIndex =
        (this.currentIndex - 1 + this.imageUrls.length) % this.imageUrls.length;
    }
  }
}