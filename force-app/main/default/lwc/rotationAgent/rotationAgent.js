import { LightningElement, wire, api, track } from 'lwc';
import { createRecord, updateRecord } from 'lightning/uiRecordApi'; 
import AGENT_ASSIGNMENT_OBJECT from '@salesforce/schema/Agent_Assignment__c'; 
import getAllCommunities from '@salesforce/apex/CommunityController.getAllCommunities'; 
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';
import COMMUNITY_OBJECT from '@salesforce/schema/Community__c';
import TYPE_FIELD from '@salesforce/schema/Community__c.Type__c';

export default class RotationAgent extends LightningElement {
    @api recordId;
    communities = []; // To hold community data
    selectedCommunities = []; // To hold selected community ids
    agentId = ''; // Assume the agent ID will be dynamically fetched
    @track selectedType;
    @track typeOptions = [];
    @track filteredCommunities = [];

    @wire(getObjectInfo, { objectApiName: COMMUNITY_OBJECT })
    objectInfo;

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: TYPE_FIELD
    })
    picklistValues({ error, data }) {
        if (data) {
            this.typeOptions = data.values.map(p => ({
                label: p.label,
                value: p.value
            }));
        } else if (error) {
            console.error('Error loading picklist values:', error);
        }
    }

    // Wire Apex to fetch communities based on selected type
    @wire(getAllCommunities, { selectedType: '$selectedType' })
    wiredCommunities({ error, data }) {
        if (data) {
            this.communities = Array.isArray(data) ? data : [];
            console.log('Fetched Communities:', this.communities); // Debug log

            // Apply filtering based on the selected type
            this.filteredCommunities = this.communities;
        } else if (error) {
            console.error('Error fetching communities:', error);
        }
    }

    connectedCallback() {
        this.agentId = this.recordId; 
        console.log('Agent id>>>' + this.agentId); // Use this.agentId instead of agentId
    }

    handleCheckboxChange(event) {
        const communityId = event.target.value;
        if (event.target.checked) {
            this.selectedCommunities = [...this.selectedCommunities, communityId];
        } else {
            this.selectedCommunities = this.selectedCommunities.filter(id => id !== communityId);
        }
    }

    handleAssignAgent() {
        // First, create an Agent_Assignment record
        this.createAgentAssignmentRecord()
            .then(agentAssignmentId => {
                // Once the Agent_Assignment is created, update the selected communities with this ID
                this.updateCommunitiesWithAssignment(agentAssignmentId);
            })
            .catch(error => {
                console.error('Error creating Agent Assignment:', error);
                this.showToast('Error', 'An error occurred while creating the Agent Assignment.', 'error');
            });
    }

    createAgentAssignmentRecord() {
        const fields = {
            'Agent__c': this.agentId, 
        };

        const recordInput = {
            apiName: AGENT_ASSIGNMENT_OBJECT.objectApiName,
            fields,
        };

        // Create the Agent_Assignment record and return its ID
        return createRecord(recordInput)
            .then(agentAssignment => {
                console.log('Agent Assignment Created: ', agentAssignment.id);
                return agentAssignment.id; // Return the ID of the created Agent_Assignment record
            })
            .catch(error => {
                console.error('Error creating Agent Assignment:', error);
                throw error; // Propagate the error to be handled later
            });
    }

    updateCommunitiesWithAssignment(agentAssignmentId) {
        // Now update all selected communities with the Agent_Assignment ID
        const communityUpdates = this.selectedCommunities.map(communityId => {
            const fields = {
                'Agent_Assignment__c': agentAssignmentId, // Use the correct lookup field API name
            };

            const recordInput = {
                fields: fields,
                recordId: communityId,
            };

            // Update the community with the Agent_Assignment__c field
            return updateRecord(recordInput);
        });

        // Perform all community updates in parallel
        Promise.all(communityUpdates)
            .then(() => {
                console.log('Communities updated with Agent Assignment.');
                this.showToast('Success', 'Agent Assignment created and communities updated successfully.', 'success');
            })
            .catch(error => {
                console.error('Error updating communities with Agent Assignment:', error);
                this.showToast('Error', 'An error occurred while updating communities.', 'error');
            });
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({
            title: title,
            message: message,
            variant: variant,
        });
        this.dispatchEvent(event);
    }

    handleTypeChange(event) {
        this.selectedType = event.detail.value; // Set selected type from picklist

        // Reset selection
        this.selectedCommunities = []; 

        console.log('Selected Type:', this.selectedType); // Debug log

        // Trigger wire to fetch communities based on selected type
    }
}