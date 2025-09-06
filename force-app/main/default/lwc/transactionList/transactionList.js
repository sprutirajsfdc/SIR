import { LightningElement, track, api, wire } from 'lwc';
import createTransaction from '@salesforce/apex/TransactionListLwc.CreateTransaction';
import TransactionData from '@salesforce/apex/TransactionListLwc.Transactionlist';
import getTransaction from '@salesforce/apex/TransactionListLwc.getTransaction';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const COLUMNS = [
    { label: 'Transaction No', fieldName: 'Name' },
    { label: 'Amount', fieldName: 'Transaction_Amount__c', type: 'currency' },
    { label: 'Date', fieldName: 'Transaction_Date__c', type: 'date' },
    { label: 'Status', fieldName: 'Status__c' },
    {
        type: 'button',
        typeAttributes: {
            label: 'Details',
            name: 'details',
            variant: 'brand'
        },
        cellAttributes: { alignment: 'center' }
    }
];

export default class TransactionList extends LightningElement {
    @api recordId;
    @track isTransactionModalOpen = false;
    @track isViewModalOpen = false;

    @track amount = '';
    @track date = '';
    @track method = '';
    @track status = '';

    @track data = [];
    @track columns = COLUMNS;

    @track TransactionRecordId;
    wiredTransactionData;

    @wire(TransactionData, { recordId: '$recordId' })
    wiredTransactions(result) {
        this.wiredTransactionData = result;
        if (result.data) {
            this.data = result.data;
        } else if (result.error) {
            console.error('Error fetching transactions:', result.error);
        }
    }

    get StatusOptions() {
        return [
            { label: 'Success', value: 'Success' },
            { label: 'Failed', value: 'Failed' },
            { label: 'Pending', value: 'Pending' }
        ];
    }

    handleTransactionCreation() {
        this.isTransactionModalOpen = true;
    }

    closeModal() {
        this.isTransactionModalOpen = false;
    }

    handleInputChange(event) {
        const field = event.target.name;
        this[field] = event.target.value;
    }

    submitTransaction() {
        if (!this.validateInputs()) return;
        this.CallApexToCreateTransaction();
    }

    validateInputs() {
        let valid = true;
        const amountField = this.template.querySelector("[data-id='amount']");
        const dateField = this.template.querySelector("[data-id='date']");
        const statusField = this.template.querySelector("[data-id='status']");

        if (!this.amount || isNaN(this.amount) || this.amount <= 0) {
            amountField.setCustomValidity("Please enter a valid amount.");
            amountField.reportValidity();
            valid = false;
        } else {
            amountField.setCustomValidity("");
        }

        if (!this.date) {
            dateField.setCustomValidity("Please select a transaction date.");
            dateField.reportValidity();
            valid = false;
        } else {
            dateField.setCustomValidity("");
        }

        if (!this.status) {
            statusField.setCustomValidity("Please select a status.");
            statusField.reportValidity();
            valid = false;
        } else {
            statusField.setCustomValidity("");
        }

        return valid;
    }

    CallApexToCreateTransaction() {
        createTransaction({
            recordId: this.recordId,
            tranAmount: parseFloat(this.amount),
            tranDate: this.date,
            method: this.method,
            status: this.status
        })
        .then(() => {
            this.showToast('Success', 'Transaction Created Successfully', 'success');
            return refreshApex(this.wiredTransactionData);
        })
        .catch(error => {
            this.showToast('Error', error.body.message, 'error');
        })
        .finally(() => {
            this.closeModal();
        });
    }

    handleRowAction(event) {
        const transID = event.detail.row.Id;
        if (!transID) {
            console.error('Transaction ID is undefined.');
            return;
        }

        this.fetchTransData(transID); // Fetch before opening modal
    }

    fetchTransData(transID) {
        getTransaction({ recrdId: transID })
        .then(result => {
            if (!result || !result.Id) {
                console.error('⚠️ Invalid transaction returned:', result);
                return;
            }

            this.TransactionRecordId = result.Id;
            this.isViewModalOpen = true;
        })
        .catch(error => {
            console.error('❌ Error fetching transaction:', error);
            this.showToast('Error', 'Failed to load transaction details.', 'error');
        });
    }

    closeDetailsModal() {
        this.isViewModalOpen = false;
    }

    recordEditSuccess() {
        this.showToast('Success', 'Transaction Updated Successfully', 'success');
        this.closeDetailsModal();
        return refreshApex(this.wiredTransactionData);
    }

    showToast(title, message, variant) {
        const event = new ShowToastEvent({ title, message, variant });
        this.dispatchEvent(event);
    }
}