import { LightningElement, track } from 'lwc';
import getInquiriesByCategory from '@salesforce/apex/InquiryDashboardController.getInquiriesByCategory';

export default class InquiryDashboard extends LightningElement {
    @track dataMap = {};
    @track loading = true;

    // Category list with emojis
    categories = [
        { symbol: '🏆', name: 'My WON Inquiries' },
        { symbol: '📧📞', name: 'Not Yet Contacted' },
        { symbol: '📵', name: 'Not Reachable' },
        { symbol: '👁️', name: 'Viewing' },
        { symbol: '🔍', name: 'Searching' },
        { symbol: '🎁', name: 'Offering' },
        { symbol: '❌', name: 'Lost Inquiries' }
    ];

    // Datatable columns
    columns = [
        {
            label: 'Inquiry Number',
            fieldName: 'inquiryUrl',
            type: 'url',
            typeAttributes: {
                label: { fieldName: 'Inquiry_Number__c' },
                target: '_self' // Open in same tab; change to '_blank' to open in new tab
            }
        },
        { label: 'Status', fieldName: 'Status__c' },
        { label: '3rd Party Agency Client', fieldName: 'agencyClientName' },
        { label: 'B2B Agent', fieldName: 'b2bAgentName' },
        { label: 'Lead Source', fieldName: 'Lead_Source__c' },
        { label: 'Project', fieldName: 'projectName' }
    ];

    // Mapped data: name, symbol, and records for each category
    get categoriesWithData() {
        return this.categories.map(category => ({
            symbol: category.symbol,
            name: category.name,
            records: this.dataMap[category.name] || []
        }));
    }

    connectedCallback() {
        this.loadData();
    }

    async loadData() {
    this.loading = true;

    for (let category of this.categories) {
        try {
            const result = await getInquiriesByCategory({ category: category.name });

            const enriched = result.map(record => ({
                ...record,
                inquiryUrl: '/' + record.Id,

                // ✅ Flatten lookup fields manually
                agencyClientName: record.X3rd_Party_Agency_Client__r?.Name || '—',
                b2bAgentName: record.B2B_Agent__r?.Name || '—',
                projectName: record.Project__r?.Name || '—'
            }));

            this.dataMap = { ...this.dataMap, [category.name]: enriched };
        } catch (error) {
            console.error(`Error loading ${category.name}:`, error);
            this.dataMap[category.name] = [];
        }
    }

    this.loading = false;
}

}