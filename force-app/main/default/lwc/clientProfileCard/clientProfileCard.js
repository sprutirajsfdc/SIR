import { LightningElement, api, wire } from 'lwc';
import getCallDetails from '@salesforce/apex/ClientProfileController.getCallDetails';

export default class ClientProfileCard extends LightningElement {
  @api recordId;
  callDetails;
  contactName;
  contactEmail;
  contactPhone;
  contactPhoto;
  agentName;
  agentEmail;
  agentPhoto;
  dominantSentimentLabel;
  dominantSentimentEmoji;
  dominantSentimentClass;

  @wire(getCallDetails, { callId: '$recordId' })
  wiredDetails({ error, data }) {
    if (data) {
      this.callDetails = data;
      this.contactName = data.Contact__r?.Name;
      this.contactEmail = data.Contact__r?.Email;
      this.contactPhone = data.Contact__r?.Mobile_Number__c;
      this.contactPhoto = data.Contact__r?.Profile_Picture__c;
      this.agentName = data.Agent__r?.Name;
      this.agentEmail = data.Agent__r?.Email;
      this.agentPhoto = data.Agent__r?.SmallBannerPhotoUrl;

      const sentiments = [
        { label: 'Anger', value: data.Sentiment_Anger__c, emoji: '😠' },
        { label: 'Frustration', value: data.Sentiment_Frustation__c, emoji: '😤' },
        { label: 'Happiness', value: data.Sentiment_Happiness__c, emoji: '😊' },
        { label: 'Neutrality', value: data.Sentiment_Neutrality__c, emoji: '😐' },
        { label: 'Sadness', value: data.Sentiment_Sadness__c, emoji: '😢' }
      ];
      sentiments.sort((a, b) => b.value - a.value);
      const top = sentiments[0];
      this.dominantSentimentLabel = top.label;
      this.dominantSentimentEmoji = top.emoji;
      this.dominantSentimentClass = top.label.toLowerCase();
    } else if (error) {
      console.error('Error fetching call details', error);
    }
  }

get contactPhotoFallback() {
  if (this.contactPhoto) {
    if (this.contactPhoto.startsWith('http')) {
      return this.contactPhoto;
    } else if (this.contactPhoto.startsWith('/')) {
      return `${window.location.origin}${this.contactPhoto}`;
    }
  }
  return 'https://www.gravatar.com/avatar/00000000000000000000000000000000?d=mp&f=y';
}

get agentPhotoFallback() {
  if (this.agentPhoto) {
    if (this.agentPhoto.startsWith('http')) {
      return this.agentPhoto;
    } else if (this.agentPhoto.startsWith('/')) {
      return `${window.location.origin}${this.agentPhoto}`;
    }
  }
  return 'https://www.gravatar.com/avatar/00000000000000000000000000000000?d=mp&f=y';
}


}