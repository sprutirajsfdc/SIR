import { LightningElement, wire, api,track } from 'lwc';
import getMatchingListingsAndInquiries from '@salesforce/apex/ListingInquiryController.getMatchingListingsAndInquiries';

export default class ListingMatch extends LightningElement {
  @api recordId;
  @track data = [];
  totalCount = 0;

  get hasData() {
    return this.data && this.data.length > 0;
  }

  columns = [
    { label: 'Serial Number', fieldName: 'serialNumber', type: 'number',hideDefaultActions: true },
    { label: 'Inquiry ID', fieldName: 'inquiryNumber',hideDefaultActions: true },
    { label: 'Contact Name', fieldName: 'contactName',hideDefaultActions: true },
    { label: 'Inquiry Owner Name', fieldName: 'ownerName' ,hideDefaultActions: true},
    { label: 'Budegt', fieldName: 'budget' ,hideDefaultActions: true},
    { label: 'Community', fieldName: 'communityName',hideDefaultActions: true },
    { label: 'SubCommunity', fieldName: 'subcommunityName',hideDefaultActions: true },
    { label: 'Inquiry Status', fieldName: 'inquiryStatus' ,hideDefaultActions: true},
    { label: 'Last Logged Activity', fieldName: 'lastlog',hideDefaultActions: true }
  ];

  @wire(getMatchingListingsAndInquiries, { listingId: '$recordId' })
  wiredResult({ data, error }) {
    if (data) {
      const enrichedData = data.map((row, index) => ({
        ...row,
        serialNumber: index + 1,
        communityName: row.communityName || '—'
      }));

      this.data = enrichedData;
      this.totalCount = enrichedData.length;
    } else if (error) {
      console.error('Error occurred:', error);
    }
  }
}