import { LightningElement, wire, track, api } from 'lwc';
import getPortalsByRegion from '@salesforce/apex/PortalController.getPortalsByRegion';
import updatePortal from '@salesforce/apex/PortalController.updatePortal';
import updateListingStatus from '@salesforce/apex/PortalController.updateListingStatus';
import getAnywhere_FieldsCustomSetting from '@salesforce/apex/PortalController.getAnywhere_FieldsCustomSetting';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getRecord } from 'lightning/uiRecordApi';
const FIELDS = [
    'Listing__c.Broker_s_Listing_ID__c',
    'Listing__c.os_Longitude_pb__c',
    'Listing__c.County__c',
    'Listing__c.Community_Propertyfinder__c',
    'Listing__c.os_ListingPrice_pb__c',
    'Listing__c.Listing_Type__c',
    'Listing__c.Owner__c',
    'Listing__c.Propertyfinder_Region__c',
    'Listing__c.os_PostalCode_pb__c',
    'Listing__c.os_TotalArea_pb__c',
    'Listing__c.os_Latitude_pb__c',
    'Listing__c.Property_Sub_Type__c',
    'Listing__c.gsir_form_a_expiry__c',
    'Listing__c.Price_Per_Unit__c'
];

export default class PortalPublishComponent extends LightningElement {
   @api recordId;
    @track portalData = [];
    @track customMetaDataAnywhere = [];
    @track listing;
    @track isModalOpen = false;
    @track requiredFieldsMessage = '';
    @track listingLoaded = false;
    @track customSettingsLoaded = false;

    isLoading = true;
    wiredPortalData;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredListing({ error, data }) {
        if (data) {
            this.listing = {};
            FIELDS.forEach(fieldPath => {
                const fieldApi = fieldPath.split('.')[1];
                this.listing[fieldApi] = data.fields[fieldApi]?.value;
            });
            this.listingLoaded = true;
            console.log('Fetched listing:', this.listing);
        } else if (error) {
            console.error('Error fetching listing:', error);
        }
    }

    @wire(getPortalsByRegion, { recordId: '$recordId' })
    wiredPortals(result) {
        this.wiredPortalData = result;

        if (result.data) {
            console.log('Raw portal data:', result.data);

            this.portalData = result.data.map(portal => {
                const isPublished = portal.portalStatus === 'Active';
                const transformed = {
                    ...portal,
                    buttonLabel: isPublished ? 'Unpublish' : 'Publish',
                    buttonVariant: isPublished ? 'destructive' : 'success'
                };
                console.log('Transformed portal:', transformed);
                return transformed;
            });

            this.isLoading = false;
        } else if (result.error) {
            console.error('Error fetching portals:', result.error);
            this.showToast('Error fetching portals', 'error');
            this.isLoading = false;
        }
    }

    connectedCallback() {
        console.log('recordId:', this.recordId);
        this.fetchCustomSettings();
    }

    fetchCustomSettings() {
        getAnywhere_FieldsCustomSetting()
            .then(data => {
                console.log('Custom settings data:', data);
                this.customMetaDataAnywhere = data.map(item => {
                    return {
                        apiName: item.API_Name__c,
                        label: item.Label,
                        record: item,
                        isRequired: item.Is_Required__c
                    };
                });
                this.customSettingsLoaded = true;
            })
            .catch(error => {
                console.error('Error retrieving custom setting:', error);
            });
    }

    handleButtonClick(event) {
        console.log('Button click event:', event);

        const portalId = event.target.dataset.id;
        let selectedPortal = this.portalData.find(p => p.Id === portalId);
        if (!selectedPortal) {
            console.warn('Portal not found for id:', portalId);
            return;
        }

        const portalName = selectedPortal.portalName;
        const isPublishing = selectedPortal.portalStatus !== 'Active';
        const publishStatus = isPublishing ? 'Publish' : 'Unpublish';

        this.isLoading = true;

        // --- SIR.com Anywhere logic ---
        if (portalName === 'SIR.com Anywhere') {
        if (isPublishing) {
            // Wait for data to load
            if (!this.listingLoaded || !this.customSettingsLoaded) {
                setTimeout(() => this.handleButtonClick(event), 100);
                return;
            }

            // 1. Check required fields
            const missingFields = this.getMissingRequiredFields();
            if (missingFields.length > 0) {
                this.requiredFieldsMessage = `Before proceeding to publish this listing, please fill in the following fields: ${missingFields.join(', ')}`;
                this.isModalOpen = true;
                this.isLoading = false;
                return;
            }

            // 2. Check media sort
            const mediaList = selectedPortal.propertyMedia || [];
            const invalidMedia = mediaList.some(media =>
                media.Sort_on_Portal_Feed__c === null ||
                media.Sort_on_Portal_Feed__c === undefined ||
                media.Sort_on_Portal_Feed__c === 9999
            );

            if (invalidMedia) {
                this.showToast('Please sort images on SortOnPortalFeed before proceeding to publish.', 'error');
                this.isLoading = false;
                return;
            }
        }

        // Proceed to update after validations
        this.updatePortalAndListing(
            portalId,
            portalName,
            isPublishing,
            `Listing successfully ${publishStatus.toLowerCase()}ed on SIR.com Anywhere`
        );
    } else {
        // Default logic for other portals remains untouched
        this.updatePortalAndListing(
            portalId,
            portalName,
            isPublishing,
            `Update successful`
        );
    }
    }

    getMissingRequiredFields() {
        const missingFields = [];
        
        this.customMetaDataAnywhere.forEach(field => {
            if (field.isRequired) {
                const fieldValue = this.listing[field.apiName];
                
                // Check for empty, null, undefined, or empty string
                if (fieldValue === null || 
                    fieldValue === undefined || 
                    fieldValue === '' || 
                    (typeof fieldValue === 'number' && isNaN(fieldValue))) {
                    missingFields.push(field.label || field.apiName);
                }
            }
        });
        
        console.log('Missing required fields:', missingFields);
        console.log('Listing data for validation:', this.listing);
        console.log('Custom metadata fields:', this.customMetaDataAnywhere);
        
        return missingFields;
    }

    updatePortalAndListing(portalId, portalName, isActive, successMessage) {
        updatePortal({
            portalId: portalId,
            portalName: portalName,
            isActive: isActive
        })
        .then(() => {
            return updateListingStatus({
                listingId: this.recordId,
                portalName: portalName,
                isPublished: isActive
            });
        })
        .then(() => refreshApex(this.wiredPortalData))
        .then(() => {
            this.showToast(successMessage, 'success');
        })
        .catch(error => {
            console.error('Portal/listing update error:', JSON.stringify(error));
            this.showToast('Error: ' + (error.body?.message || error.message), 'error');
        })
        .finally(() => {
            this.isLoading = false;
        });
    }

    handleModalClose() {
        this.isModalOpen = false;
    }

    showToast(message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: variant === 'success' ? 'Success' : 'Error',
                message,
                variant
            })
        );
    }
}