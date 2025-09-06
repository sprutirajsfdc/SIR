import { LightningElement, wire,api } from 'lwc';
import getFloorPlanImage from '@salesforce/apex/FloorPlanController.getFloorPlanImage';


export default class Floorplan extends LightningElement {
    isModalOpen = false;
    floorPlanUrl;
       @api recordId;

    @wire(getFloorPlanImage)
    wiredImage({ data, error }) {
        if (data) {
            this.floorPlanUrl = data;
        } else if (error) {
            console.error('Error fetching Floor Plan:', error);
        }
    }

    openModal() {
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
    }
}