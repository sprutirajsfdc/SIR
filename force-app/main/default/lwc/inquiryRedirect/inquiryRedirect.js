import { LightningElement, track, wire, api } from 'lwc';
import getInquiries from '@salesforce/apex/InquirySelector.getFilteredInquiries';
import redirectInquiries from '@salesforce/apex/InquiryRedirectionService.redirectInquiries';
import getUsers from '@salesforce/apex/UserSelector.getActiveUsers';
import getGroups from '@salesforce/apex/GroupSelector.getAssignmentGroups';
import getProjects from '@salesforce/apex/ProjectSelector.getActiveProjects';

import INQUIRY_OBJECT from '@salesforce/schema/Inquiry__c';
import STATUS_FIELD from '@salesforce/schema/Inquiry__c.Status__c';
import LEAD_SOURCE_FIELD from '@salesforce/schema/Inquiry__c.Lead_Source__c';
import SUBSTATUS_FIELD from '@salesforce/schema/Inquiry__c.Sub_Status__c';

import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { getPicklistValues, getObjectInfo } from 'lightning/uiObjectInfoApi';
export default class InquiryRedirect extends LightningElement {
    // State tracking
    @track showStep1 = true;
    @track showStep2 = false;
    @track showStep3 = false;
    @track showDownloadButtons = false;
    @track allSubStatusOptions = [];
    @track status = '';
    @track substatus = '';
    @track daysOld = 3;
    @track leadSource = '';
    @track projectId = '';
    @track ownerId = '';
    
    @track inquiries = [];
    @track selectedInquiries = [];

    @track selectedUserIds = [];
    @track selectedGroupId = '';
    @track assignmentType = 'users';
    @track newStatus = '';
    @track updateStatus = false;
    @track selectedUpdates = [];

    @track isLoading = false;
    @track error;

    @track statusOptions = [];
     @track substatusOptions =[];
    @track leadSourceOptions = [];
    @track projectOptions = [];
    @track userOptions = [];
    @track groupOptions = [];
    @track ownerOptions = [];

    @track successRecords = [];
@track failedRecords = [];
@track showDownloadButtons = false;

    debugMode = true;

    assignmentTypeOptions = [
        { label: 'Specific Users', value: 'users' },
        { label: 'Assignment Group', value: 'group' }
    ];

    updateOptions = [
        { label: 'Update Owner', value: 'owner' },
        { label: 'Update Status', value: 'status' }
    ];

    columns = [
        { label: 'Name', fieldName: 'Name', type: 'text' },
        { label: 'Project', fieldName: 'ProjectName', type: 'text' },
        { label: 'Status', fieldName: 'Status__c', type: 'text' },
        {
            label: 'Last Activity',
            fieldName: 'LastActivityLoggedOn__c',
            type: 'date',
            typeAttributes: { year: 'numeric', month: 'short', day: '2-digit' }
        },
       { label: 'Current Owner', fieldName: 'OwnerName', type: 'text' },
    ];

     @wire(getObjectInfo, { objectApiName: INQUIRY_OBJECT })
    objectInfo;

    // Corrected picklist wiring for Status field
    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: STATUS_FIELD
    })
    wiredStatusPicklist({ error, data }) {
        if (data) {
            this.statusOptions = data.values;
        } else if (error) {
            this.showToast('Error', 'Failed to load Status options', 'error');
        }
    }

    // Corrected picklist wiring for Substatus field
    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: SUBSTATUS_FIELD
    })
    wiredSubstatusPicklist({ error, data }) {
        if (data) {
            this.substatusControllerValues = data.controllerValues;
            this.allSubStatusOptions = data.values;
        } else if (error) {
            this.showToast('Error', 'Failed to load Substatus options', 'error');
        }
    }

    @wire(getPicklistValues, {
        recordTypeId: '$objectInfo.data.defaultRecordTypeId',
        fieldApiName: LEAD_SOURCE_FIELD
    })
    wiredLeadSourcePicklist({ error, data }) {
        if (data) {
            this.leadSourceOptions = data.values;
        } else if (error) {
            this.showToast('Error', 'Failed to load Lead Source options', 'error');
        }
    }

    connectedCallback() {
        this.loadProjects();
        this.loadUsers();
        this.loadGroups();
    }

    loadProjects() {
        getProjects()
            .then(result => {
                this.projectOptions = result.map(p => ({ label: p.Name, value: p.Id }));
            })
            .catch(err => this.showToast('Error', 'Failed to load projects', 'error'));
    }

    loadUsers() {
        getUsers()
            .then(result => {
                this.userOptions = result.map(user => ({ label: user.Name, value: user.Id }));
                this.ownerOptions = this.userOptions;
            })
            .catch(err => this.showToast('Error', 'Failed to load users', 'error'));
    }

    loadGroups() {
        getGroups()
            .then(result => {
                this.groupOptions = result.map(g => ({ label: g.Name, value: g.Id }));
            })
            .catch(err => this.showToast('Error', 'Failed to load groups', 'error'));
    }

    // Event Handlers
    handleProjectChange(event) { this.projectId = event.detail.value; }

 handleStatusChange(event) {
        this.status = event.detail.value;
        this.substatus = '';

        const controllerKey = this.substatusControllerValues[this.status];

        if (controllerKey === undefined) {
            this.substatusOptions = [];
            return;
        }

        // Filter substatus options based on controller value
        this.substatusOptions = this.allSubStatusOptions.filter(opt => 
            opt.validFor.includes(controllerKey)
        );
    }


handleSubStatusChange(event) {
        this.substatus = event.detail.value;
    }
    handleDaysChange(event) { this.daysOld = event.detail.value; }
    handleLeadSourceChange(event) { this.leadSource = event.detail.value; }
   handleOwnerChange(event) {
    this.ownerId = event.detail.value;
    this.loadInquiries();
}



    handleUserSelect(event) { this.selectedUserIds = event.detail.value; }
    handleGroupChange(event) { this.selectedGroupId = event.detail.value; }
    handleAssignmentTypeChange(event) {
        this.assignmentType = event.detail.value;
        this.selectedUserIds = [];
        this.selectedGroupId = '';
    }
    handleNewStatusChange(event) { this.newStatus = event.detail.value; }

    handleUpdateOptionsChange(event) {
        this.selectedUpdates = event.detail.value;
        this.updateStatus = this.selectedUpdates.includes('status');
    }

    handleSelection(event) {
        this.selectedInquiries = event.detail.selectedRows.map(row => row.Id);
    }

    get showUserSelection() { return this.assignmentType === 'users'; }
    get showGroupSelection() { return this.assignmentType === 'group'; }

    // loadInquiries() {
    //     this.isLoading = true;

    //     getInquiries({
    //         projectId: this.projectId,
    //         status: this.status,
    //         daysOld: this.daysOld,
    //         leadSource: this.leadSource,
    //         ownerId: this.ownerId
    //     })
    //         .then(data => {
    //             this.inquiries = (data || []).map(item => ({
    //                 ...item,
    //                 ProjectName: item.Project__r?.Name || '',
    //                 OwnerName: item.Owner?.Name || ''
    //             }));

    //             if (!data || data.length === 0) {
    //                 this.showToast('Info', 'No inquiries found', 'info');
    //             }
    //         })
    //         .catch(error => {
    //             this.showToast('Error', 'Failed to load inquiries', 'error');
    //             this.inquiries = [];
    //         })
    //         .finally(() => this.isLoading = false);
    // }
    loadInquiries() {
    this.isLoading = true;

    const filters = {};

    if (this.projectId) filters.projectId = this.projectId;
    if (this.status) filters.status = this.status;
    if (this.substatus) filters.substatus = this.substatus;
    if (this.leadSource) filters.leadSource = this.leadSource;
    if (this.ownerId) filters.ownerId = this.ownerId;

    // Always include daysOld if it’s a valid number
    if (this.daysOld !== null && this.daysOld !== undefined) {
        filters.daysOld = parseInt(this.daysOld, 10);
    }

    getInquiries(filters)
        .then(data => {
            this.inquiries = (data || []).map(item => ({
                ...item,
                ProjectName: item.Project__r?.Name || '',
                OwnerName: item.Owner?.Name || ''
            }));

            if (!data || data.length === 0) {
                this.showToast('Info', 'No inquiries found', 'info');
            }
        })
        .catch(error => {
            this.showToast('Error', 'Failed to load inquiries', 'error');
            this.inquiries = [];
        })
        .finally(() => this.isLoading = false);
}

handleReassign() {
    if (!this.selectedInquiries || this.selectedInquiries.length === 0) {
        this.showToast('Error', 'Please select at least one inquiry to reassign.', 'error');
        return;
    }

    if (this.assignmentType === 'users') {
        if (!this.selectedUserIds || this.selectedUserIds.length === 0) {
            this.showToast('Error', 'Please select at least one user for assignment.', 'error');
            return;
        }
        //commented for round robin user update start
        if (this.selectedInquiries.length !== this.selectedUserIds.length) {
            this.showToast('Error', 'Please select an equal number of inquiries and users for 1:1 assignment.', 'error');
            return;
        }
        //commented for round robin user update start

        // Build inquiry-to-user mapping

        //commented for round robin user update start
        const inquiryToUserMap = {};
        for (let i = 0; i < this.selectedInquiries.length; i++) {
            inquiryToUserMap[this.selectedInquiries[i]] = this.selectedUserIds[i];
        }
        // console.log('inquiryToUserMap:-'+JSON.stringify(inquiryToUserMap));
        //commented for round robin user update start
        this.sendReassignmentRequest(); //updated this.sendReassignmentRequest(inquiryToUserMap) for round robin user update

    } else if (this.assignmentType === 'group') {

        if (!this.selectedGroupId) {
            this.showToast('Error', 'Please select a group for assignment.', 'error');
            return;
        }

        this.sendReassignmentRequest();

    } else {
        this.showToast('Error', 'Invalid assignment type selected.', 'error');
    }
}

sendReassignmentRequest() {
    const input = {
        inquiryIds: this.selectedInquiries,
        assignmentType: this.assignmentType,
        userIds: this.assignmentType === 'users' ? this.selectedUserIds : null , // Avoid ambiguity //added this.selectedUserIds for round robin user update
        groupId: this.assignmentType === 'group' ? this.selectedGroupId : null,
        updateStatus: this.updateStatus,
        newStatus: this.updateStatus ? this.newStatus : ''
    };

    this.isLoading = true;
    redirectInquiries({ input: JSON.parse(JSON.stringify(input)) })
        .then(result => {
            this.successRecords = (result.success || []).map(record => ({
                ...record,
                Owner_Name: record.Owner?.Name || '',
                Owner_Id: record.Owner?.Id || '',
                Project__r_Name: record.Project__r?.Name || '',
                Project__r_Id: record.Project__r?.Id || ''
            }));

            this.failedRecords = (result.failure || []).map(failure => ({
                Id: failure.record?.Id || '',
                OwnerId: failure.record?.OwnerId || '',
                Status__c: failure.record?.Status__c || '',
                Project__c: failure.record?.Project__c || '',
                LastActivityLoggedOn__c: failure.record?.LastActivityLoggedOn__c || '',
                Owner_Name: failure.record?.Owner?.Name || '',
                Owner_Id: failure.record?.Owner?.Id || '',
                Project__r_Name: failure.record?.Project__r?.Name || '',
                Project__r_Id: failure.record?.Project__r?.Id || '',
                Error_Message: failure.errorMessage || 'Unknown error during reassignment'
            }));

            const successCount = this.successRecords.length;
            const failCount = this.failedRecords.length;

            this.showToast(
                'Redirect Summary',
                `✅ ${successCount} success | ❌ ${failCount} failed`,
                failCount === 0 ? 'success' : 'warning'
            );

            this.loadInquiries();
            this.resetSelections();
            this.showDownloadButtons = successCount > 0 || failCount > 0;
        })
        .catch(error => {
            console.error('Reassign error:', error);
            this.showToast(
                'Error',
                error.body?.message || error.message || 'Failed to reassign inquiries',
                'error'
            );
        })
        .finally(() => {
            this.isLoading = false;
        });
}



  getControllerIndex(value) {
        return this.statusOptions.findIndex(opt => opt.value === value);
    }

    isValueValidFor(index, validForEncoded) {
        const bits = this.base64ToBitSet(validForEncoded);
        return bits[index];
    }

    base64ToBitSet(base64) {
        const keyStr = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
        const bitSet = [];
        let bitIndex = 0;

        for (let char of base64) {
            const val = keyStr.indexOf(char);
            for (let j = 5; j >= 0; j--) {
                bitSet[bitIndex++] = !!(val & (1 << j));
            }
        }

        return bitSet;
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    resetSelections() {
        this.selectedInquiries = [];
        this.selectedUserIds = [];
        this.selectedGroupId = '';
        this.template.querySelector('lightning-datatable')?.clearSelection();
    }
handleReset() {
    // Reset all filter fields to defaults
    this.projectId = '';
    this.status = '';
    this.substatus = '';
    this.daysOld = 3;
    this.leadSource = '';
    this.ownerId = '';

    // Reset inquiry list and selections
    this.inquiries = [];
    this.selectedInquiries = [];

    // Reset assignment selections
    this.assignmentType = 'users';
    this.selectedUserIds = [];
    this.selectedGroupId = '';
    this.selectedUpdates = [];
    this.updateStatus = false;
    this.newStatus = '';

    // Reset download buttons visibility
    this.showDownloadButtons = false;
    this.successRecords = [];
    this.failedRecords = [];

    // Reset to step 1
    this.goToStep1();

    // Optionally, show a toast
    this.showToast('Reset', 'Filters and selections have been reset', 'info');
}

    // Step Navigation
    goToStep1() {
        this.showStep1 = true;
        this.showStep2 = false;
        this.showStep3 = false;
    }

    goToStep2() {
        if (!this.inquiries.length) {
            this.showToast('Warning', 'Please load inquiries first', 'warning');
            return;
        }
        this.showStep1 = false;
        this.showStep2 = true;
        this.showStep3 = false;
    }

    goToStep3() {
        if (!this.selectedInquiries.length) {
            this.showToast('Warning', 'Select inquiries before proceeding', 'warning');
            return;
        }
        this.showStep1 = false;
        this.showStep2 = false;
        this.showStep3 = true;
    }

downloadSuccess() {
    if (!this.successRecords || this.successRecords.length === 0) {
        this.showToast('Info', 'No successful records to download', 'info');
        return;
    }
    this.exportCsv(this.successRecords, 'Inquiry_Success.csv');
}

downloadFailure() {
    if (!this.failedRecords || this.failedRecords.length === 0) {
        this.showToast('Info', 'No failed records to download', 'info');
        return;
    }
    this.exportCsv(this.failedRecords, 'Redirected_Failure.csv');
}

exportCsv(data, fileName) {
    try {
        // Define headers including Error_Message
        const headers = [
            'Id', 'OwnerId', 'Status__c', 'Project__c', 'LastActivityLoggedOn__c',
            'Owner_Name', 'Owner_Id', 'Project__r_Name', 'Project__r_Id', 'Error_Message'
        ];

        // Process CSV content
        const csvContent = [
            headers.join(','), // header row
            ...data.map(record => 
                headers.map(header => {
                    // Get value and handle empty cases
                    const value = record[header] !== undefined ? record[header] : '';
                    // Escape quotes and wrap in quotes
                    return `"${String(value).replace(/"/g, '""')}"`;
                }).join(',')
            )
        ].join('\r\n');

        // Create download
        const element = document.createElement('a');
        const encodedUri = encodeURI('data:text/csv;charset=utf-8,' + csvContent);
        element.setAttribute('href', encodedUri);
        element.setAttribute('download', fileName);
        element.style.display = 'none';
        document.body.appendChild(element);
        element.click();
        setTimeout(() => {
            document.body.removeChild(element);
        }, 100);
        
    } catch (error) {
        console.error('CSV Generation Error:', error);
        this.showToast('Error', 'Failed to generate CSV file', 'error');
    }
}

downloadCSV(content, filename) {
    const element = document.createElement('a');
    const encodedUri = encodeURI('data:text/csv;charset=utf-8,' + content);
    element.setAttribute('href', encodedUri);
    element.setAttribute('download', filename);
    element.style.display = 'none';
    document.body.appendChild(element);
    element.click();
    setTimeout(() => {
        document.body.removeChild(element);
    }, 100);
}

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}