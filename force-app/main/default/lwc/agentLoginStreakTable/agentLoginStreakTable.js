import { LightningElement, track, wire } from 'lwc';
import getAgentsLoginStreak from '@salesforce/apex/AgentLoginStreakController.getAgentsLoginStreak';

export default class AgentLoginStreakTable extends LightningElement {
    @track agents = [];
    @track paginatedData = [];
    @track error;

    page = 1;
    pageSize = 10;
    totalPages = 0;

    columns = [
        { label: 'Agent Name', fieldName: 'agentName',sortable: true },
        { label: 'Login Streak', fieldName: 'loginStreak', type: 'number',sortable: true },
        {
            label: 'Last Login Time',
            fieldName: 'lastLoginTime',
            type: 'date',
            typeAttributes: {
                year: 'numeric',
                month: 'short',
                day: 'numeric',
                hour: '2-digit',
                minute: '2-digit'
            }
        },
        {
            label: 'Login Duration',
            fieldName: 'loginDurationFormatted',
            type: 'text',
            sortable: true
        }
    ];

    @wire(getAgentsLoginStreak)
    wiredAgents({ error, data }) {
        if (data) {
            const formattedData = data.map(agent => {
                const duration = agent.loginDurationMinutes || 0;
                const totalSeconds = duration * 60;

                const hours = Math.floor(totalSeconds / 3600);
                const minutes = Math.floor((totalSeconds % 3600) / 60);
                const seconds = totalSeconds % 60;

                const formatted = [
                    hours.toString().padStart(2, '0'),
                    minutes.toString().padStart(2, '0'),
                    seconds.toString().padStart(2, '0')
                ].join(':');

                return {
                    ...agent,
                    loginDurationFormatted: formatted
                };
            });

            this.agents = formattedData;
            this.totalPages = Math.ceil(this.agents.length / this.pageSize);
            this.page = 1; // Reset to first page
            this.updatePaginatedData();
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.agents = [];
            this.paginatedData = [];
        }
    }

    updatePaginatedData() {
        const start = (this.page - 1) * this.pageSize;
        const end = this.page * this.pageSize;
        this.paginatedData = this.agents.slice(start, end);
    }
    sortedBy;
sortedDirection;

handleSort(event) {
    const { fieldName, sortDirection } = event.detail;
    this.sortedBy = fieldName;
    this.sortedDirection = sortDirection;

    const cloneData = [...this.agents];

    cloneData.sort((a, b) => {
        let valA = a[fieldName] || '';
        let valB = b[fieldName] || '';

        // Convert to lowercase for case-insensitive string sorting
        if (typeof valA === 'string') valA = valA.toLowerCase();
        if (typeof valB === 'string') valB = valB.toLowerCase();

        return sortDirection === 'asc'
            ? valA > valB ? 1 : valA < valB ? -1 : 0
            : valA < valB ? 1 : valA > valB ? -1 : 0;
    });

    this.agents = cloneData;
    this.page = 1; // reset to page 1 on sort
    this.updatePaginatedData();
}


    handlePrevious() {
        if (this.page > 1) {
            this.page--;
            this.updatePaginatedData();
        }
    }

    handleNext() {
        if (this.page < this.totalPages) {
            this.page++;
            this.updatePaginatedData();
        }
    }

    get isPreviousDisabled() {
        return this.page <= 1;
    }

    get isNextDisabled() {
        return this.page >= this.totalPages;
    }

    get currentPage() {
        return this.page;
    }

    get totalPagesCount() {
        return this.totalPages;
    }
}