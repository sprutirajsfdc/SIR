import { LightningElement, api ,track, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import fetchUnitData from '@salesforce/apex/InstallmentButtonLwc.fetchUnitData';
import ExistingInstallment from '@salesforce/apex/InstallmentButtonLwc.ExistingInstallment';
import CreateStandardInstallment from '@salesforce/apex/InstallmentButtonLwc.CreateStandardInstallment';
import CreateCustomInstallment from '@salesforce/apex/InstallmentButtonLwc.CreateCustomInstallment';
const FIELDS = ['Payment_Structure__c.Name', 'Payment_Structure__c.Unit_Sales_Price__c'];

export default class InstallmentPlanButtons extends LightningElement {
    @api recordId;
    @track isCustomModalOpen = false;
    @track isStandardModalOpen = false;    
    @track paymentName;
    @track TotalAmount; 
    @track booking;
    @track spa;
    @track sixMonthsAfterSpa;
    @track twelveMonthsAfterSpa;
    @track uponHandover;
    @track error;
    @track Installments = [{ id: 1, name: '', percent: '', dueDate: '' }];
    
    connectedCallback() {
        console.log('Record ID in connectedCallback:', this.recordId);
        if (!this.recordId) {
            console.error('⚠️ Record ID is missing! Ensure this component is placed on a Record Page.');
        }
    }

    // Fetching both fields in one @wire method
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredRecord({ error, data }) {
        if (data) {
            console.log('Fetched Data:', JSON.stringify(data)); 
            this.paymentName = data.fields.Name.value || 'N/A';
            this.TotalAmount = data.fields.Unit_Sales_Price__c.value || 0;
        } else if (error) {
            console.error('Error fetching record:', error);
        }
    }

    handleInputChange(event) {
        const { name, value } = event.target;
        this[name] = value;
    }

    // Handle Name Change
    handleNameChange(event) {
        const id = event.target.dataset.id;
        const value = event.target.value;

        this.updateInstallment(id, 'name', value);
    }

    // Handle Percentage Change
    handlePercentageChange(event) {
        const id = event.target.dataset.id;
        let value = event.target.value;
        
        value = value ? parseFloat(value) : 0; // Ensure a valid decimal number

        this.updateInstallment(id, 'percent', value);
    }

    // Handle Due Date Change
    handleDueDateChange(event) {
        const id = event.target.dataset.id;
        const value = event.target.value;

        this.updateInstallment(id, 'dueDate', value);
    }

    // Common function to update installments array
    updateInstallment(id, field, value) {
        this.Installments = this.Installments.map(installment =>
            installment.id == id ? { ...installment, [field]: value } : installment
        );

        console.log('Updated Installments:', JSON.stringify(this.Installments));
    }

    get disableRemoveButton() {
        return this.Installments.length === 1;
    }
    
    addInstallment() {
        this.Installments = [
            ...this.Installments,
            { id: Date.now(), name: '', percent: '',  dueDate: '' }
        ];
    }

    removeInstallment(event) {
        const idToRemove = event.target.dataset.id;
        this.Installments = this.Installments.filter(inst => inst.id != idToRemove);
    }

    submitCustomInstallments() {
        console.log('Submitting Installments:', this.Installments);
        this.CustomInstallmentsCreation();
        this.isCustomModalOpen = false;
    }
    
    submitStandardInstallments() {

        if (!this.recordId) {
            console.error('Record ID is missing!');
            this.showToast('Error', 'Record ID is missing. Please check the component placement.', 'error');
            return;
        }

        ExistingInstallment({ recordId: this.recordId })
            .then(result => {
                console.log('Existing Installment Check:', result);
                if (result) {
                    this.showToast('Error', 'Already installments are created.', 'error');
                } else {
                     
                    this.isStandardModalOpen = false;
                    this.StandardInstallmentsCreation();
                }
            })
            .catch(error => {
                console.error('Error checking existing installments:', error);
                this.showToast('Error', 'An error occurred while checking installments.', 'error');
            });
       
        
    }
    
    handleStandardPlan() {
        this.isStandardModalOpen = true;
        this.fetchUnitDataFromApex();
    }

    handleCustomPlan() {
        console.log('Custom Installment Plan Button Clicked');
        this.isCustomModalOpen = true;
    }

    closeModal() {
        this.isCustomModalOpen = false;
    }
    
    closeStandardModal() {
        this.isStandardModalOpen = false;
    }
    fetchUnitDataFromApex() {
        if (!this.recordId) {
            console.log('Record ID is missing!');
            return;
        }

        fetchUnitData({ recordId: this.recordId })
            .then(data => {
                console.log('Fetched Data:', JSON.stringify(data));

                this.booking = data?.Unit__r?.Booking__c || 'N/A';
                this.spa = data?.Unit__r?.SPA__c || 'N/A';
                this.sixMonthsAfterSpa = data?.Unit__r?.X6_Months_After_SPA__c || 'N/A';
                this.twelveMonthsAfterSpa = data?.Unit__r?.X12_Months_After_SPA__c || 'N/A';
                this.uponHandover = data?.Unit__r?.Upon_Handover__c || 'N/A';

                this.error = undefined;
            })
            .catch(error => {
                console.error('Error fetching data:', error);
                this.error = error;
            });
    }

    StandardInstallmentsCreation() {
        if (!this.recordId) {
            console.error('❌ Record ID is missing!');
            this.showToast('Error', 'Record ID is missing. Please check the component placement.', 'error');
            return;
        }
        if (!this.TotalAmount || this.TotalAmount <= 0|| this.booking == 'N/A' || this.spa == 'N/A' || this.sixMonthsAfterSpa == 'N/A' || 
            this.twelveMonthsAfterSpa == 'N/A' || this.uponHandover == 'N/A') {
            console.error('❌ Invalid Installment data:', {
                TotalAmount: this.TotalAmount,
                Booking: this.booking,
                SPA: this.spa,
                SixMonthsAfterSPA: this.sixMonthsAfterSpa,
                TwelveMonthsAfterSPA: this.twelveMonthsAfterSpa,
                UponHandover: this.uponHandover
            });
    
            this.showToast('Error', 'Installment percentage or amount is missing or invalid.', 'error');
            return;
        }
        CreateStandardInstallment({ 
            totalAmount: this.TotalAmount, 
            paymentId: this.recordId,
            booking: this.booking || 0,
            spa: this.spa || 0,
            sixSpa: this.sixMonthsAfterSpa || 0,
            twelveSpa: this.twelveMonthsAfterSpa || 0,
            uponHandover: this.uponHandover || 0
         })
        .then(() => {
            this.showToast('Success', 'Standard Installments Successfully Created.', 'success');
        })
        .catch(error => {
            console.error('❌ Error creating installments:', error);
            this.showToast('Error', 'An error occurred while creating installments.', 'error');
        });
    }


    CustomInstallmentsCreation() {
        console.log('Submitting Installments:', JSON.stringify(this.Installments));
        if (!this.recordId) {
            this.showToast('Error', 'Record ID is missing.', 'error');
            return;
        }
    
        CreateCustomInstallment({  
            Installments: this.Installments,
            paymentId: this.recordId ,
            totalAmount: this.TotalAmount
        })
        .then(() => {
            this.showToast('Success', 'Custom Installments Successfully Created.', 'success');
        })
        .catch(error => {
            console.error('❌ Error creating installments:', error);
            this.showToast('Error', 'An error occurred while creating installments.', 'error');
        });
    }
    
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}