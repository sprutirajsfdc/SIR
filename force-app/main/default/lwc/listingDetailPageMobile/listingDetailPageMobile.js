import { LightningElement, api, track, wire } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import getFieldSetFields from '@salesforce/apex/ListingDetailPageMobile.getFieldSetFields';

export default class DetailPageMobile extends LightningElement {
  @api recordId;
  @api fieldSetApiName = 'DetailPageMobile';
  @api maxFields = 20;
  @api objectApiName; 

  @track rows = [];
  expanded = false;     
  loading = false;      
  ready = false;        
  hasLoaded = false;    
  currencyIsoCode = 'USD';

  effectiveObjectApiName;
  fieldsFromSet = [];         
  requestedFieldPaths = null;  
  _wantInit = false;

  @wire(getRecord, { recordId: '$recordId', fields: ['Id'] })
  baseWire({ data, error }) {
    if (data && !this.objectApiName) {
      this.effectiveObjectApiName = data.apiName;
      if (this.expanded && this._wantInit && !this.hasLoaded) this.init();
    }
    if (error) {
      console.warn('Base wire (object detect) error', error);
    }
  }

  connectedCallback() {
    if (this.objectApiName) {
      this.effectiveObjectApiName = this.objectApiName;
    }
  }

  onToggle() {
    this.expanded = !this.expanded;
    if (this.expanded && !this.hasLoaded) {
      this._wantInit = true;
      this.init();
    }
  }

  async init() {
    if (this.loading || this.hasLoaded) return;
    if (!this.recordId) return;

    if (!this.effectiveObjectApiName) return;

    this.loading = true;
    try {
      this.fieldsFromSet = await getFieldSetFields({
        objectApiName: this.effectiveObjectApiName,
        fieldSetApiName: this.fieldSetApiName || 'DetailPageMobile',
        maxFields: this.maxFields
      });

      const paths = (this.fieldsFromSet || []).map(
        f => `${this.effectiveObjectApiName}.${f.apiName}`
      );

      if (this.fieldsFromSet.some(f => (f.dataType || '').toUpperCase() === 'CURRENCY')) {
        const curPath = `${this.effectiveObjectApiName}.CurrencyIsoCode`;
        if (!paths.includes(curPath)) paths.push(curPath);
      }

      const idPath = `${this.effectiveObjectApiName}.Id`;
      if (!paths.includes(idPath)) paths.push(idPath);

      this.requestedFieldPaths = paths;
    } catch (e) {

      console.error('Init (field set) error', e);
      this.rows = [];
      this.ready = true;
      this.loading = false;
      this.hasLoaded = true;
    }
  }

  @wire(getRecord, { recordId: '$recordId', fields: '$requestedFieldPaths' })
  recordWire({ data, error }) {
    if (data) {
      try {
        const cur = data.fields?.CurrencyIsoCode?.value;
        if (cur) this.currencyIsoCode = cur;
      } catch (_) {}

      this.rows = this.buildRowsFrom(data);
      this.ready = true;
      this.hasLoaded = true;
      this.loading = false;
    } else if (error) {
      console.error('Record wire error', error);
      this.rows = [];
      this.ready = true;
      this.hasLoaded = true;
      this.loading = false;
    }
  }

  buildRowsFrom(rec) {
    if (!rec || !this.fieldsFromSet?.length) return [];
    return this.fieldsFromSet.map((f, i) => {
      const key = `${i}-${f.apiName}`;
      const fd = rec.fields?.[f.apiName]; 
      const raw = fd?.value;
      const display = fd?.displayValue;
      const value = display ?? raw;

      const type = (f.dataType || '').toUpperCase();
      const isEmpty = value === null || value === undefined || value === '';

      const base = {
        key,
        label: f.label || f.apiName,
        value,
        isEmpty,
        isText: false,
        isPhone: false,
        isEmail: false,
        isUrl: false,
        isDate: false,
        isDateTime: false,
        isCurrency: false,
        isPercent: false,
        isNumber: false,
        isBoolean: false,
        telHref: null,
        mailHref: null,
        urlHref: null
      };

      if (isEmpty) return { ...base, isEmpty: true };

      switch (type) {
        case 'PHONE':   return { ...base, isPhone: true,  telHref: `tel:${value}` };
        case 'EMAIL':   return { ...base, isEmail: true,  mailHref: `mailto:${value}` };
        case 'URL':     return { ...base, isUrl: true,    urlHref: this.ensureHttp(value) };
        case 'DATE':    return { ...base, isDate: true };
        case 'DATETIME':return { ...base, isDateTime: true };
        case 'CURRENCY':return { ...base, isCurrency: true };
        case 'PERCENT': return { ...base, isPercent: true };
        case 'DOUBLE':
        case 'INTEGER':
        case 'LONG':
        case 'DECIMAL': return { ...base, isNumber: true };
        case 'BOOLEAN': return { ...base, isBoolean: true };
        default:        return { ...base, isText: true };
      }
    });
  }

  ensureHttp(u) {
    try {
      const s = String(u || '').trim();
      if (!s) return '';
      if (/^(https?:)?\/\//i.test(s) || /^mailto:|^tel:/i.test(s)) return s;
      return `https://${s}`;
    } catch {
      return u;
    }
  }

  get tileBtnClass() { return `tile-btn ${this.expanded ? 'expanded' : ''}`; }
  get panelClass()   { return `card compact panel ${this.expanded ? 'open' : ''}`; }
  get ariaExpanded() { return String(this.expanded); }
}