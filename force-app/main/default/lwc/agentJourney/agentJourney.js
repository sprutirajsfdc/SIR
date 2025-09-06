import { LightningElement, api, track, wire } from 'lwc';
import getAgentJourneyData from '@salesforce/apex/AgentJourneyController.getAgentJourneyData';
import { CurrentPageReference } from 'lightning/navigation';
import { NavigationMixin } from 'lightning/navigation';
export default class AgentJourney extends NavigationMixin(LightningElement) {
   @api agentId;
    @track agent;
    @track inquiries = [];
    @track expandedInquiries = {};
    @track error;
    @track totalClosingsCount = 0;
    @track filterStatus = 'All';

    allTasks = [];

    statusCounts = {
        'Not Yet Contacted': 0,
        'Not Reachable': 0,
        'Searching': 0,
        'Viewing': 0,
        'Offering': 0,
        'Won': 0
    };

    totalClosingAmount = 0;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference?.state?.c__agentId) {
            this.agentId = currentPageReference.state.c__agentId;
            this.loadData();
        }
    }

    toggleInquiry(event) {
        const id = event.currentTarget.dataset.id;
        this.expandedInquiries = {
            ...this.expandedInquiries,
            [id]: !this.expandedInquiries[id]
        };
    }

    loadData() {
        getAgentJourneyData({ agentId: this.agentId })
            .then(result => {
                this.agent = result.agent;
                this.allTasks = result.tasks;

                // Reset counts
                this.statusCounts = {
                    'Not Yet Contacted': 0,
                    'Not Reachable': 0,
                    'Searching': 0,
                    'Viewing': 0,
                    'Offering': 0,
                    'Won': 0
                };
                this.totalClosingAmount = 0;
                this.totalClosingsCount = 0;

                const inquiryMap = {};

                result.inquiries.forEach(inq => {
                    const closings = inq.RelationshipName__r || [];

                    if (inq.Status__c && this.statusCounts.hasOwnProperty(inq.Status__c)) {
                        this.statusCounts[inq.Status__c]++;
                    }

                    if (inq.Status__c === 'Won' && closings.length > 0) {
                        this.totalClosingsCount += closings.length;
                        closings.forEach(c => {
                            this.totalClosingAmount += c.Closing_Price_SAR__c || 0;
                        });
                    }

                    inquiryMap[inq.Id] = {
                        ...inq,
                        ContactName: inq.Contact__r?.Name || 'N/A',
                        CreatedDate: this.formatDateTime(inq.CreatedDate),
                        LastModifiedDate: this.formatDateTime(inq.LastModifiedDate),
                        Closings: closings.map(c => ({
                            ...c,
                            ClosingDate__c: this.formatDateTime(c.ClosingDate__c),
                            Accounted_Date__c: this.formatDateTime(c.Accounted_Date__c),
                            ProjectName: c.Project__r?.Name || 'N/A',
                            UnitName: c.Winning_Inquiry__r?.Name || 'N/A'
                        })),
                        relatedTasks: [],
                        isWon: inq.Status__c === 'Won'
                    };
                });

                this.allTasks.forEach(task => {
                    const relatedInquiry = inquiryMap[task.WhatId];
                    if (relatedInquiry) {
                        relatedInquiry.relatedTasks.push({
                            ...task,
                            ActivityDate: this.formatDateTime(task.ActivityDate)
                        });
                    }
                });

                this.inquiries = Object.values(inquiryMap);
                this.error = undefined;
            })
            .catch(error => {
                this.error = error.body?.message || error.message;
                this.agent = undefined;
                this.inquiries = [];
            });
    }

    formatDateTime(dateStr) {
        if (!dateStr) return '';
        const date = new Date(dateStr);
        const options = {
            day: '2-digit',
            month: '2-digit',
            year: 'numeric',
            hour: '2-digit',
            minute: '2-digit',
            hour12: true
        };
        const formatted = new Intl.DateTimeFormat('en-GB', options).format(date);
        const [day, month, year] = formatted.split(',')[0].split('/');
        const time = formatted.split(',')[1].trim();
        return `${day}/${month}/${year} at ${time}`;
    }

    // Computed Getters for counts
    get notYetContactedCount() {
        return this.statusCounts['Not Yet Contacted'] || 0;
    }
    get notReachableCount() {
        return this.statusCounts['Not Reachable'] || 0;
    }
    get searchingCount() {
        return this.statusCounts['Searching'] || 0;
    }
    get viewingCount() {
        return this.statusCounts['Viewing'] || 0;
    }
    get offeringCount() {
        return this.statusCounts['Offering'] || 0;
    }
    get wonCount() {
        return this.statusCounts['Won'] || 0;
    }
    get totalClosingAmountFormatted() {
        return this.totalClosingAmount.toFixed(2);
    }
    get totalInquiries() {
        return this.inquiries?.length || 0;
    }

    get inquiriesWithExpanded() {
        return this.inquiries.map(inq => ({
            ...inq,
            isExpanded: this.expandedInquiries[inq.Id] === true
        }));
    }

    get filteredInquiries() {
    if (this.filterStatus === 'All') {
        return this.inquiriesWithExpanded;
    }
    return this.inquiriesWithExpanded.filter(inq => inq.Status__c === this.filterStatus);
}


    get formattedLastLoginDate() {
        return this.agent?.LastLoginDate ? this.formatDateTime(this.agent.LastLoginDate) : '';
    }

    get totalClosingsCountFormatted() {
        return this.totalClosingsCount;
    }

    get profileName() {
        return this.agent?.Profile?.Name || 'N/A';
    }

    navigateToInquiry(event) {
        event.stopPropagation(); // Prevent accordion toggle
        const inquiryId = event.currentTarget.dataset.id;
        const baseUrl = window.location.origin;
        const fullUrl = `${baseUrl}/lightning/r/Inquiry__c/${inquiryId}/view`;
        window.open(fullUrl, '_blank');
    }

    handleSummaryClick(event) {
        const status = event.currentTarget.dataset.status;
        this.filterStatus = status;
    }
    handleRefresh() {
  window.location.reload();
        this.dispatchEvent(new CustomEvent('refresh'));
        eval("$A.get('e.force:refreshView').fire();");
}

}