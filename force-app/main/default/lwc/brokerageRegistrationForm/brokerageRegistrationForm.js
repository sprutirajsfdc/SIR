import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class BrokerageRegistrationForm extends LightningElement {
    @api recordId; // This gets the Contact Id when component is placed on Contact record page
    isModalOpen = false;

    openModal() {
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
    }

    handleSuccess(event) {
        this.dispatchEvent(
            new ShowToastEvent({
                title: "Success",
                message: "Brokerage Registration created",
                variant: "success"
            })
        );
        this.closeModal();
    }
}