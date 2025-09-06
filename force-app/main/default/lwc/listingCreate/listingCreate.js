import { LightningElement, wire, track } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ListingCreate extends NavigationMixin(LightningElement) {
 handleSuccess(event) {
        const listingId = event.detail.id;

        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Listing created successfully!',
                variant: 'success'
            })
        );

        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: listingId,
                objectApiName: 'Listing__c',
                actionName: 'view'
            }
        });
    }
     handleCancel(){
         this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Listing__c',
                actionName: 'home'
            }
        });
    }
}