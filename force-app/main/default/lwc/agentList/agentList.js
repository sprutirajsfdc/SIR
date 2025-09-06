import { LightningElement, track } from 'lwc';
import getAgents from '@salesforce/apex/AgentJourneyController.getAgents';
import { NavigationMixin } from 'lightning/navigation';

export default class AgentList extends NavigationMixin(LightningElement) {
     @track agents = [];
    @track filteredAgents = [];

    nameFilter = '';
    profileFilter = '';

    connectedCallback() {
        getAgents()
            .then(result => {
                // Safely extract nested fields for rendering
                this.agents = result.map(agent => ({
                    ...agent,
                    SmallPhotoUrl: agent.SmallPhotoUrl || '', // fallback if needed
                    Title: agent.Title || 'N/A',
                    Department: agent.Department || 'N/A',
                    ProfileName: agent.Profile && agent.Profile.Name ? agent.Profile.Name : 'N/A'
                }));
                this.filteredAgents = [...this.agents];
            })
            .catch(error => {
                console.error('Error fetching agents:', error);
            });
    }
     handleNameFilter(event) {
        this.nameFilter = event.target.value.toLowerCase();
        this.applyFilters();
    }

    handleProfileFilter(event) {
        this.profileFilter = event.target.value.toLowerCase();
        this.applyFilters();
    }
     applyFilters() {
        this.filteredAgents = this.agents.filter(agent => {
            const nameMatches = agent.Name.toLowerCase().includes(this.nameFilter);
            const profileMatches = agent.ProfileName.toLowerCase().includes(this.profileFilter);
            return nameMatches && profileMatches;
        });
    }
handleResetFilters() {
    this.nameFilter = '';
    this.profileFilter = '';
    this.filteredAgents = [...this.agents];

}
    // Navigates to Agent Journey app page with agentId as state
    handleViewJourney(event) {
        const agentId = event.currentTarget.dataset.id;
        this[NavigationMixin.Navigate]({
            type: 'standard__navItemPage',
            attributes: {
                apiName: 'Agent_Journey' // ⚠️ Replace with your actual App Page API name
            },
            state: {
                c__agentId: agentId
            }
        });
    }
}