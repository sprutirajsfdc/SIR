import { LightningElement, wire, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

import getAccountWithFilters from '@salesforce/apex/ListingController.getAccountWithFilters';
import getFilteredData from '@salesforce/apex/ListingController.getFilteredData';
import getFilterFieldLabelAndAPI from '@salesforce/apex/ListingController.getFilterFieldLabelAndAPI';
import getTableFieldLabelAndAPI from '@salesforce/apex/ListingController.getTableFieldLabelAndAPI';
import getCommunityOptions from '@salesforce/apex/ListingController.getCommunityOptions';
import getSubCommunityOptions from '@salesforce/apex/ListingController.getSubCommunityOptions';

// Schema for picklists
import { getObjectInfo, getPicklistValues } from 'lightning/uiObjectInfoApi';
import LISTING_OBJECT from '@salesforce/schema/Listing__c';
import PROPERTY_TYPE_FIELD from '@salesforce/schema/Listing__c.Property_Type__c';
import STATUS_FIELD from '@salesforce/schema/Listing__c.Status__c';
import MANDATE_FIELD from '@salesforce/schema/Listing__c.Mandate__c';

export default class ListingManager extends NavigationMixin(LightningElement) {
    // ------------------ DATA & TABLE ------------------
    @track columns = [];
    @track data = [];
    @track paginatedData = [];
    @track filterFieldsData = [];
    @track filters = {};
    @track listingSummary = {};
    // ------------------ PAGINATION ------------------
    @track totalRecords = 0;
    @track pageSize = 10;
    @track currentPage = 1;
    totalPages = 1;
    pageSizeOptions = [
        { label: '5', value: '5' },
        { label: '10', value: '10' },
        { label: '50', value: '50' },
        { label: '100', value: '100' }
    ];

    @track showModal = false;
    @track previewImages = [];
    @track currentImageIndex = 0;

    @track communityOptions = [];
    @track selectedCommunityValues = [];
    @track isDropdownOpen = false;

    @track subCommunityOptions = [];
    @track selectedSubCommunityValues = [];
    @track isSubDropdownOpen = false;

    // ------------------ FILTER MODAL ------------------
    @track isFilterModalOpen = false;
    @track propertyTypeOptions = [];
    @track statusOptions = [];
    @track mandateOptions = [];
    recordTypeId;
    @track error;

    // Selected filter values
    @track referenceNumber = '';
    @track propertyType = '';
    @track status = '';
    @track mandate = '';
    @track size = '';
    @track bedroom = '';
    @track address = '';
    @track isSale = true;
    get listingTypeLabel() {
        return this.isSale ? 'Sale' : 'Rent';
    }
    // ------------------ FILTER MODAL ------------------
    // ------------------ ROW DETAILS MODAL ------------------
    @track selectedRecordId;
    @track selectedRowData = [];
    isRowDetailsModalOpen = false;

    // ------------------ WIRES ------------------
    @wire(getObjectInfo, { objectApiName: LISTING_OBJECT })
    objectInfo({ data, error }) {
        if (data) {
            this.recordTypeId = data.defaultRecordTypeId;
        } else if (error) {
            this.error = error;
        }
    }

    @wire(getPicklistValues, { recordTypeId: '$recordTypeId', fieldApiName: PROPERTY_TYPE_FIELD })
    wiredPropertyType({ data, error }) {
        if (data) this.propertyTypeOptions = data.values;
        else this.error = error;
    }

    @wire(getPicklistValues, { recordTypeId: '$recordTypeId', fieldApiName: STATUS_FIELD })
    wiredStatus({ data, error }) {
        if (data) this.statusOptions = data.values;
        else this.error = error;
    }

    @wire(getPicklistValues, { recordTypeId: '$recordTypeId', fieldApiName: MANDATE_FIELD })
    wiredMandate({ data, error }) {
        if (data) this.mandateOptions = data.values;
        else this.error = error;
    }
    // ------------------ WIRES ------------------

    get disablePrevious() {
        return this.currentPage === 1;
    }

    get disableNext() {
        return this.currentPage >= this.totalPages;
    }

    connectedCallback() {
        this.fetchDataWithFilters();
        this.fetchMetadata();
        getCommunityOptions()
        .then(data => {
            this.communityOptions = data.map(rec => ({
                label: rec.Name,
                value: rec.Id,
                selected: false
            }));
        })
        .catch(error => this.showError(error));
         getSubCommunityOptions()
            .then(data => {
                this.subCommunityOptions = data.map(rec => ({
                    label: rec.Name,
                    value: rec.Id,
                    selected: false
                }));
            })
            .catch(error => this.showError(error));
    }
    
    @track searchKeyword = '';

    get filteredCommunityOptions() {
        if (!this.searchKeyword) return this.communityOptions;
        const keyword = this.searchKeyword.toLowerCase();
        return this.communityOptions.filter(opt => opt.label.toLowerCase().includes(keyword));
    }

    handleCommunitySearch(event) {
        this.searchKeyword = event.target.value;
    }


    get selectedCommunityNames() {
        return this.communityOptions
            .filter(opt => opt.selected)
            .map(opt => opt.label)
            .join(', ');
    }

    toggleDropdown() {
        this.isDropdownOpen = !this.isDropdownOpen;
    }

    handleCommunitySelection(event) {
        const value = event.target.dataset.value;
        this.communityOptions = this.communityOptions.map(opt => {
            if (opt.value === value) {
                return { ...opt, selected: !opt.selected };
            }
            return opt;
        });

        // Update selected values
        this.selectedCommunityValues = this.communityOptions
            .filter(opt => opt.selected)
            .map(opt => opt.value);

        if (this.selectedCommunityValues.length > 0) {
            this.filters = { ...this.filters, Community__c: this.selectedCommunityValues.join(',') };
        } else {
            const updatedFilters = { ...this.filters };
            delete updatedFilters.Community__c;
            this.filters = updatedFilters;
        }

        this.refreshData(); // manually call Apex refresh
    }
    @track subSearchKeyword = '';
    get filteredSubCommunityOptions() {
            if (!this.subSearchKeyword) return this.subCommunityOptions;
            const keyword = this.subSearchKeyword.toLowerCase();
            return this.subCommunityOptions.filter(opt => opt.label.toLowerCase().includes(keyword));
        }

        handleSubCommunitySearch(event) {
            this.subSearchKeyword = event.target.value;
        }

    get selectedSubCommunityNames() {
        return this.subCommunityOptions.filter(opt => opt.selected).map(opt => opt.label).join(', ');
    }

    toggleSubDropdown() {
        this.isSubDropdownOpen = !this.isSubDropdownOpen;
    }

    handleSubCommunitySelection(event) {
        const value = event.target.dataset.value;
        this.subCommunityOptions = this.subCommunityOptions.map(opt => {
            if (opt.value === value) {
                return { ...opt, selected: !opt.selected };
            }
            return opt;
        });

        this.selectedSubCommunityValues = this.subCommunityOptions
            .filter(opt => opt.selected)
            .map(opt => opt.value);

        if (this.selectedSubCommunityValues.length > 0) {
            this.filters = { ...this.filters, Sub_Community__c: this.selectedSubCommunityValues.join(',') };
        } else {
            const updatedFilters = { ...this.filters };
            delete updatedFilters.Sub_Community__c;
            this.filters = updatedFilters;
        }

        this.refreshData();
    }
    /*
    @wire(getAccountWithFilters, { limitRecords: 100, filters: '$filters' })
    accountData({ data, error }) {
        if (data) {
            this.data = data.map(record => ({
                ...record,
                OwnerName: record.Owner?.Name || '',
                CommunityName: record.Community__r?.Name || '',
                SubCommunityName: record.Sub_Community__r?.Name || '',
                recordUrl: '/' + record.Id,
                MediaJSON: record.Feature_Media__c
            }));
            this.totalRecords = this.data.length;
            this.calculateListingSummary();
            this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
            this.currentPage = 1;
            this.applyPagination();
        } else if (error) {
            this.showError(error);
        }
    }
    */
    fetchMetadata() {
        getFilterFieldLabelAndAPI()
            .then(result => {
                const parsed = JSON.parse(result);
                this.filterFieldsData = parsed
                    .filter(field => field.apiName !== 'OwnerId')
                    .map(field => ({
                        ...field,
                        isPicklist: field.type === 'PICKLIST',
                        isTextInput: field.type !== 'PICKLIST',
                        picklistOptions: field.picklistValues
                            ? field.picklistValues.map(value => ({ label: value, value }))
                            : []
                    }));
            })
            .catch(error => this.showError(error));

        getTableFieldLabelAndAPI()
            .then(result => {
                const parsed = JSON.parse(result);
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
                        return { label: field.label, fieldName: field.apiName, type: 'text' };
                    }
                });

                // Add Preview Icon Column
                this.columns.push({
                    type: 'button-icon',
                    typeAttributes: {
                        iconName: 'utility:expand', // Example standard icon similar to ⤢
                        name: 'show_details',
                        title: 'Show Details',
                        variant: 'border-filled'
                    }
                });
            })
            .catch(error => this.showError(error));
    }
    /*
    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;

        if (actionName === 'preview') {
            this.showImagesFromJson(row.Feature_Media__c);
            console.log('Preview JSON:', row.Feature_Media__c);
        }
    }
     
    handleRowActions(event) {
        const actionName = event.detail.action?.name;
        const row = event.detail.row;
        if (actionName === 'show_details' && row?.Id) {
            this.selectedRecordId = row.Id;
            // this.isRowDetailsModalOpen = true; // if using modal
            console.log('Row Id in : selectedRecordId', row.Id);
        }
    }
    */ 
    // --------***********---------- ROW DETAILS button click------------------*******
    handleRowActions(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;

        if (actionName === 'show_details') {
            //this.selectedRecordId = this.selectedRecordId === row.Id ? null : row.Id;
            this.selectedRecordId = row.Id;
            console.log('selectedRecordId Row Id:', this.selectedRecordId);
            this.isRowDetailsModalOpen = true;

            // Convert row object into key/value array
            this.selectedRowData = Object.keys(row).map(key => {
                return { field: key, value: row[key] };
            });

            console.log('Full Row Data:', JSON.stringify(this.selectedRowData));
            }
    }
    closeRowDetailsModal() {
        this.isRowDetailsModalOpen = false;
    }
    // --------***********---------- ROW DETAILS button click------------------*******
    showImagesFromJson(jsonString) {
    if (!jsonString) {
        this.showError({ message: 'No media found for this record.' });
        return;
    }

    try {
            const parsed = typeof jsonString === 'string' ? JSON.parse(jsonString) : jsonString;
            const images = [];

        for (let category in parsed) {
            const urls = parsed[category];
            if (Array.isArray(urls)) {
                urls.forEach(url => {
                    images.push({ category, url });
                });
            }
        }

        if (images.length === 0) {
            this.showError({ message: 'No images found in media JSON.' });
            return;
        }

            this.previewImages = images;
            this.showModal = true;
        } catch (error) {
            console.error('Invalid JSON:', error);
            this.showError({ message: 'Invalid Media JSON format' });
        }
    }


    closeModal() {
        this.showModal = false;
        this.previewImages = [];
    }

    handleFilterChange(event) {
        const { name } = event.target;
        let selectedValue;

        if (event.detail && event.detail.recordId !== undefined) {
            selectedValue = event.detail.recordId;
        } else {
            selectedValue = event.target.value;
        }

        if (!selectedValue) {
            const updatedFilters = { ...this.filters };
            delete updatedFilters[name];
            this.filters = updatedFilters;
        } else {
            this.filters = { ...this.filters, [name]: selectedValue };
        }

        this.refreshData();
    }

    handleReset() {
        this.filters = {};

        // Reset standard inputs
        const inputs = this.template.querySelectorAll(
            'lightning-input, lightning-combobox, lightning-record-picker'
        );
        inputs.forEach(input => input.value = null);

        // Reset Community selections
        this.communityOptions = this.communityOptions.map(opt => ({ ...opt, selected: false }));
        this.selectedCommunityValues = [];
        this.isDropdownOpen = false;

        // Reset Sub Community selections
        this.subCommunityOptions = this.subCommunityOptions.map(opt => ({ ...opt, selected: false }));
        this.selectedSubCommunityValues = [];
        this.isSubDropdownOpen = false;

        this.refreshData();
    }


    handleRecordsPerPage(event) {
        this.pageSize = parseInt(event.target.value, 10);
        this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
        this.currentPage = 1;
        this.applyPagination();
    }

    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.applyPagination();
        }
    }

    handleNext() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.applyPagination();
        }
    }

    applyPagination() {
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.paginatedData = this.data.slice(start, end);
    }

    refreshData() {
        getAccountWithFilters({ limitRecords: 100, filters: this.filters })
            .then(data => {
                this.data = data.map(record => ({
                    ...record,
                    OwnerName: record.Owner?.Name || '',
                    CommunityName: record.Community__r?.Name || '',
                    SubCommunityName: record.Sub_Community__r?.Name || '',
                    recordUrl: '/' + record.Id,
                    MediaJSON: record.Media_JSON__c
                }));
                this.totalRecords = this.data.length;
                this.calculateListingSummary();
                this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
                this.currentPage = 1;
                this.applyPagination();
            })
            .catch(error => this.showError(error));
    }

    showError(error) {
        this.dispatchEvent(new ShowToastEvent({
            title: 'Error',
            message: error.body?.message || error.message,
            variant: 'error'
        }));
    }
    prevImage() {
    if (this.currentImageIndex > 0) {
        this.currentImageIndex--;
    } else {
        this.currentImageIndex = this.previewImages.length - 1; // loop to last image
    }
}

    nextImage() {
        if (this.currentImageIndex < this.previewImages.length - 1) {
            this.currentImageIndex++;
        } else {
            this.currentImageIndex = 0; // loop to first image
        }
    }
    get currentImage() {
        return this.previewImages && this.previewImages.length > 0
            ? this.previewImages[this.currentImageIndex]
            : {};
    }
    calculateListingSummary() {
        const summary = {};

        this.data.forEach(record => {
            const statusRaw = record.Status__c;
            const status = (statusRaw && statusRaw.trim() !== '') ? statusRaw.trim() : 'Unknown';

            const price = parseFloat(record.os_ListingPrice_pb__c) || 0;
            const currencyCode = record.CurrencyIsoCode || 'USD';

            if (!summary[status]) {
                summary[status] = { count: 0, totalPrice: 0, currencyCode };
            }

            summary[status].count++;
            summary[status].totalPrice += price;
        });

        this.listingSummary = summary;
    }


get listingSummaryArray() {
  if (!this.listingSummary) {
    return [];
  }

  return Object.keys(this.listingSummary)
    .map(key => {
      const item = this.listingSummary[key];
      if (!item) return null;  // skip if item is undefined/null

      const currencyCode = item.currencyCode || 'USD'; // fallback
      const formatter = new Intl.NumberFormat('en-US', {
        style: 'currency',
        currency: currencyCode,
        minimumFractionDigits: 2,
      });

      return {
        status: key,
        count: item.count,
        totalPriceFormatted: formatter.format(item.totalPrice)
      };
    })
    .filter(item => item !== null);  // remove null entries
}
    // ------------------ FILTER MODAL ------------------
    openFilterModal() {
        this.isFilterModalOpen = true;
    }

    closeFilterModal() {
        this.isFilterModalOpen = false;
    }

    handleFilterFieldChange(event) {
        this[event.target.name] = event.target.value;
        this.fetchDataWithFilters(); // Fetch immediately on change
    }

    handleToggleChange(event) {   // FIXED name to match HTML
        this.isSale = event.target.checked;
        this.fetchDataWithFilters(); // Fetch immediately
    }

    handleFilterReset() {
        this.propertyType = '';
        this.status = '';
        this.mandate = '';
        this.size = '';
        this.bedroom = '';
        this.address = '';
        // Reset standard inputs
        const inputs = this.template.querySelectorAll(
            'lightning-input, lightning-combobox, lightning-record-picker'
        );
        inputs.forEach(input => input.value = null);

        // Reset Community selections
        this.communityOptions = this.communityOptions.map(opt => ({ ...opt, selected: false }));
        this.selectedCommunityValues = [];
        this.isDropdownOpen = false;

        // Reset Sub Community selections
        this.subCommunityOptions = this.subCommunityOptions.map(opt => ({ ...opt, selected: false }));
        this.selectedSubCommunityValues = [];
    }

    handleFilter() {
        console.log('Applied filters:', {
            propertyType: this.propertyType,
            status: this.status,
            mandate: this.mandate,
            size: this.size,
            bedroom: this.bedroom,
            address: this.address,
            listingType: this.isSale ? 'Sale' : 'Rent'
        });
        this.closeFilterModal();
        this.fetchDataWithFilters();
    }
    // ------------------ FILTER MODAL ------------------

    fetchDataWithFilters() {
        getFilteredData({
            limitRecords: null,
            referenceNumber: this.referenceNumber,
            propertyType: this.propertyType,
            status: this.status,
            mandate: this.mandate,
            size: this.size,
            bedroom: this.bedroom,
            address: this.address,
            listingType: this.isSale ? 'Sale' : 'Rent',
            community: this.communityOptions.filter(option => option.selected).map(option => option.value),
            subCommunity: this.subCommunityOptions.filter(option => option.selected).map(option => option.value)
        })
        .then(data => {
            this.data = data.map(record => ({
                ...record,
                OwnerName: record.Owner?.Name || '',
                CommunityName: record.Community__r?.Name || '',
                SubCommunityName: record.Sub_Community__r?.Name || '',
                recordUrl: '/' + record.Id,
                MediaJSON: record.Media_JSON__c
            }));
            this.totalRecords = this.data.length;
            this.calculateListingSummary();
            this.totalPages = Math.ceil(this.totalRecords / this.pageSize);
            this.currentPage = 1;
            this.applyPagination();
        })
        .catch(error => {
            console.error('Error fetching data:', error);
            this.dispatchEvent(
                new ShowToastEvent({
                    title: 'Error',
                    message: 'Failed to fetch data. Please try again.',
                    variant: 'error'
                })
            );
        });
    }
}