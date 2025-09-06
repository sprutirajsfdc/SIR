import { LightningElement, api, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';

const FIELDS = [
    'Call_Detail__c.Agent__r.Name',
    'Call_Detail__c.Contact__r.Name',
    'Call_Detail__c.Transcript__c',
    'Call_Detail__c.Arabic_Transcript__c',
    'Call_Detail__c.Call_id__c',
    'Call_Detail__c.Call_Date__c',
    'Call_Detail__c.From_Name__c',
    'Call_Detail__c.To_Name__c',
    'Call_Detail__c.From_Number__c',
    'Call_Detail__c.To_Number__c',
    'Call_Detail__c.Direction__c',
    'Call_Detail__c.Queue_Name__c',
    'Call_Detail__c.Duration__c',
    'Call_Detail__c.Result__c',
    'Call_Detail__c.Action__c',
    'Call_Detail__c.Type__c',
    'Call_Detail__c.Call_Platform__c',
    'Call_Detail__c.Recording_Content_URL__c',
    'Call_Detail__c.Recording_Link__c',
    'Call_Detail__c.Sentiment__c',
    'Call_Detail__c.Sentiment_Anger__c',
    'Call_Detail__c.Sentiment_Frustation__c',
    'Call_Detail__c.Sentiment_Happiness__c',
    'Call_Detail__c.Sentiment_Neutrality__c',
    'Call_Detail__c.Sentiment_Sadness__c',
    'Call_Detail__c.Q1__c', 'Call_Detail__c.Q2__c', 'Call_Detail__c.Q3__c',
    'Call_Detail__c.Q4__c', 'Call_Detail__c.Q5__c', 'Call_Detail__c.Q6__c',
    'Call_Detail__c.Q7__c', 'Call_Detail__c.Q8__c', 'Call_Detail__c.Q9__c',
    'Call_Detail__c.Q10__c', 'Call_Detail__c.Q11__c'
];

const OPTIONAL_FIELDS = [
    'Call_Detail__c.Agent__r.Name',
    'Call_Detail__c.Contact__r.Name'
];

export default class CallDetailsLayoutData extends LightningElement {
    @api recordId;
    record;
    error;

    showTranscriptSection = true;
    showBTSection = false;
    showSentimentSection = false;
    showQuestionsSection = false;

    @wire(getRecord, {
        recordId: '$recordId',
        fields: FIELDS,
        optionalFields: OPTIONAL_FIELDS
    })
    wiredRecord({ error, data }) {
        if (data) {
            this.record = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.record = undefined;
        }
    }

    // Tab class getters
    get transcriptClass() {
        return this.showTranscriptSection ? 'section-tab active' : 'section-tab';
    }

    get btClass() {
        return this.showBTSection ? 'section-tab active' : 'section-tab';
    }

    get sentimentClass() {
        return this.showSentimentSection ? 'section-tab active' : 'section-tab';
    }

    get questionsClass() {
        return this.showQuestionsSection ? 'section-tab active' : 'section-tab';
    }

    // Tab handlers
    showTranscript() {
        this.showTranscriptSection = true;
        this.showBTSection = false;
        this.showSentimentSection = false;
        this.showQuestionsSection = false;
    }

    showBT() {
        this.showTranscriptSection = false;
        this.showBTSection = true;
        this.showSentimentSection = false;
        this.showQuestionsSection = false;
    }

    showSentiment() {
        this.showTranscriptSection = false;
        this.showBTSection = false;
        this.showSentimentSection = true;
        this.showQuestionsSection = false;
    }

    showQuestions() {
        this.showTranscriptSection = false;
        this.showBTSection = false;
        this.showSentimentSection = false;
        this.showQuestionsSection = true;
    }

    // Get transcript as plain string
    get transcript() {
        return this.record?.fields?.Transcript__c?.value || 'No transcript available.';
    }

    get Arabictranscript() {
        return this.record?.fields?.Arabic_Transcript__c?.value || 'No transcript available.';
    }

    // Details fields
    get btDetails() {
        if (!this.record) return [];
        const f = this.record.fields;

        const agentName = f.Agent__r?.value?.fields?.Name?.value || '';
        const contactName = f.Contact__r?.value?.fields?.Name?.value || '';

        return [
            { label: 'Agent', value: agentName, className: 'sentiment-item', style: '' },
            { label: 'Contact', value: contactName, className: 'sentiment-item', style: '' },
            { label: 'Call ID', value: f.Call_id__c.value, className: 'sentiment-item', style: '' },
            { label: 'Call Date', value: f.Call_Date__c.value, className: 'sentiment-item', style: '' },
            { label: 'From Name', value: f.From_Name__c.value, className: 'sentiment-item', style: '' },
            { label: 'To Name', value: f.To_Name__c.value, className: 'sentiment-item', style: '' },
            { label: 'From Number', value: f.From_Number__c.value, className: 'sentiment-item', style: '' },
            { label: 'To Number', value: f.To_Number__c.value, className: 'sentiment-item', style: '' },
            { label: 'Direction', value: f.Direction__c.value, className: 'sentiment-item', style: '' },
            { label: 'Queue Name', value: f.Queue_Name__c.value, className: 'sentiment-item', style: '' },
            { label: 'Duration', value: f.Duration__c.value, className: 'sentiment-item', style: '' },
            { label: 'Result', value: f.Result__c.value, className: 'sentiment-item', style: '' },
            { label: 'Action', value: f.Action__c.value, className: 'sentiment-item', style: '' },
            { label: 'Type', value: f.Type__c.value, className: 'sentiment-item', style: '' },
            { label: 'Call Platform', value: f.Call_Platform__c.value, className: 'sentiment-item', style: '' },
            { label: 'Recording Content URL', value: f.Recording_Content_URL__c.value, className: 'sentiment-item', style: '' },
            { label: 'Recording Link', value: f.Recording_Link__c.value, className: 'sentiment-item', style: '' }
        ];
    }

    // Sentiment metrics
    get sentiments() {
        if (!this.record) return [];
        const f = this.record.fields;
        return [
            { label: 'Overall Sentiment', value: f.Sentiment__c.value },
            { label: 'Anger', value: f.Sentiment_Anger__c.value },
            { label: 'Frustration', value: f.Sentiment_Frustation__c.value },
            { label: 'Happiness', value: f.Sentiment_Happiness__c.value },
            { label: 'Neutrality', value: f.Sentiment_Neutrality__c.value },
            { label: 'Sadness', value: f.Sentiment_Sadness__c.value }
        ];
    }

    // Call questions/flags
    get questions() {
        if (!this.record) return [];
        const f = this.record.fields;
        return [
            { label: 'Did the client mention their name?', value: f.Q1__c?.value },
            { label: 'Did the client mention their email address?', value: f.Q2__c?.value },
            { label: 'Did the client confirm if they made the inquiry themselves?', value: f.Q3__c?.value },
            { label: 'Is the client enquiring for a property for themselves or on behalf of someone else (e.g. broker, surveyor, evaluator)?', value: f.Q4__c?.value },
            { label: 'Did they mention a budget?', value: f.Q5__c?.value },
            { label: 'Did they mention the number of bedrooms?', value: f.Q6__c?.value },
            { label: 'Did they mention a preferred area?', value: f.Q7__c?.value },
            { label: 'Did they mention a timeline to buy or rent?', value: f.Q8__c?.value },
            { label: 'Is their property search currently on hold?', value: f.Q9__c?.value },
            { label: 'Is the client interested in buying, renting, viewing, or letting a property?', value: f.Q10__c?.value },
            { label: 'Did the client say they already bought or sold a property?', value: f.Q11__c?.value }
        ];
    }

    getTileClass(item) {
        return item.isTranscript ? 'sentiment-item full-span' : 'sentiment-item';
    }

    getTranscriptStyle(item) {
        return item.isTranscript ? 'white-space: pre-wrap;' : '';
    }
}