import { LightningElement,api,wire} from 'lwc';
import getUnitStatusCounts from '@salesforce/apex/UnitCardController.getUnitStatusCounts';
export default class UnitStatusCounter extends LightningElement {
    @api recordId; // Set by Lightning Record Page (Project Id)
  sold = 0;
  available = 0;
  hold = 0;
  total = 0;

  @wire(getUnitStatusCounts, { projectId: '$recordId' })
  wiredCounts({ error, data }) {
    if (data) {
      this.sold = data['Sold'] || 0;
      this.available = data['Available'] || 0;
      this.hold = data['On Hold'] || 0;
      this.total = data['Total'] || 0;
    } else if (error) {
      console.error('Error loading unit status counts', error);
    }
  }
  
}