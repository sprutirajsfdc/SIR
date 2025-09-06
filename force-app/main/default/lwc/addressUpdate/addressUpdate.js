import { LightningElement, api, track } from 'lwc';
import updateAddressFields from '@salesforce/apex/AddressUpdateController.updateAddressFields';
export default class AddressUpdate extends LightningElement {
  @api recordId;

    @track address = {
        street: '',
        city: '',
        state: '',
        postalCode: '',
        country: ''
    };

    handleAddressChange(event) {
        const addr = event.detail;
        this.address.street = addr.street;
        this.address.city = addr.city;
        this.address.state = addr.province;
        this.address.postalCode = addr.postalCode;
        this.address.country = addr.country;
    }

    updateAddress() {
        updateAddressFields({
            recordId: this.recordId,
            city: this.address.city,
            state: this.address.state,
            street: this.address.street,
            postalCode: this.address.postalCode,
            country: this.address.country
        })
        .then(() => {
            alert('Address & Coordinates Updated!');
        })
        .catch(error => {
            console.error('Update failed:', error);
        });
    }
}