import { LightningElement, api, wire } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import getSimilarByCommunity from '@salesforce/apex/SimilarListingsCommunityController.getSimilarByCommunity';
import getSimilarByPrice from '@salesforce/apex/SimilarListingsPriceController.getSimilarByPrice';
import getSimilarByCity from '@salesforce/apex/SimilarListingsCityController.getSimilarByCity';

const DEFAULT_THUMB = '/resource/default_thumbnail';

export default class SimilarListingCommunity extends NavigationMixin(LightningElement) {
  @api recordId;
  @api currency = 'SAR'; 

  communityListings = [];
  priceListings = [];
  cityListings = [];

  isLoadingCommunity = true;
  isLoadingPrice = true;
  isLoadingCity = true;

  errorCommunity;
  errorPrice;
  errorCity;

  skeletonItems = [1, 2, 3, 4];

  @wire(getSimilarByCommunity, { listingId: '$recordId' })
  wiredCommunity({ data, error }) {
    this.isLoadingCommunity = false;
    if (data) {
      this.communityListings = (data || []).map((x) => this.mapTile(x));
      this.errorCommunity = undefined;
    } else if (error) {
      console.error('getSimilarByCommunity error:', JSON.stringify(error));
      this.errorCommunity = 'Error loading community listings.';
      this.communityListings = [];
    }
  }

  @wire(getSimilarByPrice, { listingId: '$recordId' })
  wiredPrice({ data, error }) {
    this.isLoadingPrice = false;
    if (data) {
      this.priceListings = (data || []).map((x) => this.mapTile(x));
      this.errorPrice = undefined;
    } else if (error) {
      console.error('getSimilarByPrice error:', JSON.stringify(error));
      this.errorPrice = 'Error loading price-range listings.';
      this.priceListings = [];
    }
  }

  @wire(getSimilarByCity, { listingId: '$recordId' })
  wiredCity({ data, error }) {
    this.isLoadingCity = false;
    if (data) {
      this.cityListings = (data || []).map((x) => this.mapTile(x));
      this.errorCity = undefined;
    } else if (error) {
      console.error('getSimilarByCity error:', JSON.stringify(error));
      this.errorCity = 'Error loading city listings.';
      this.cityListings = [];
    }
  }

  get hasCommunity()     { return !this.isLoadingCommunity && this.communityListings.length > 0; }
  get showEmptyCommunity(){ return !this.isLoadingCommunity && !this.errorCommunity && this.communityListings.length === 0; }

  get hasPrice()         { return !this.isLoadingPrice && this.priceListings.length > 0; }
  get showEmptyPrice()   { return !this.isLoadingPrice && !this.errorPrice && this.priceListings.length === 0; }

  get hasCity()          { return !this.isLoadingCity && this.cityListings.length > 0; }
  get showEmptyCity()    { return !this.isLoadingCity && !this.errorCity && this.cityListings.length === 0; }

  mapTile(x) {
    return {
      Id: x.Id,
      Name: x.Name,
      autoId: x.autoId || '—',
      CommunityName: x.CommunityName || '—',
      City: x.City || '—',
      listingType: x.listingType || '—',
      thumbnailUrl: x.ThumbnailUrl || DEFAULT_THUMB,
      priceText: this.formatPrice(x.ListingPrice),
      bedrooms: this.toIntOrDash(x.Bedrooms),
      bathrooms: this.toIntOrDash(x.Bathrooms)
    };
  }

  formatPrice(value) {
    if (value == null || isNaN(value)) return '—';
    try {
      return new Intl.NumberFormat('en-US', {
        style: 'currency',
        currency: this.currency || 'SAR',
        maximumFractionDigits: 0
      }).format(Number(value));
    } catch (e) {
      return `${this.currency || 'SAR'} ${Number(value).toLocaleString('en-US')}`;
    }
  }

  toIntOrDash(v) {
    if (v === null || v === undefined) return '—';
    const n = Number(v);
    return Number.isFinite(n) ? Math.trunc(n) : '—';
  }

  navigateToListing(event) {
    const recordId = event.currentTarget?.dataset?.id;
    if (!recordId) return;
    this[NavigationMixin.Navigate]({
      type: 'standard__recordPage',
      attributes: { recordId, objectApiName: 'Listing__c', actionName: 'view' }
    });
  }

  onViewAll() {
    this[NavigationMixin.Navigate]({
      type: 'standard__objectPage',
      attributes: { objectApiName: 'Listing__c', actionName: 'list' },
      state: { filterName: 'Recent' }
    });
  }
}