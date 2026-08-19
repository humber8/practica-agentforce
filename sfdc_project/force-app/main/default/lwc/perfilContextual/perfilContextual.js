import { LightningElement, api, wire } from 'lwc';
import { getRecord, getFieldValue } from 'lightning/uiRecordApi';

import INDUSTRY_FIELD from '@salesforce/schema/Account.Industry';
import TYPE_FIELD from '@salesforce/schema/Account.Type';
import PHONE_FIELD from '@salesforce/schema/Account.Phone';
import WEBSITE_FIELD from '@salesforce/schema/Account.Website';
import RATING_FIELD from '@salesforce/schema/Account.Rating';
import REVENUE_FIELD from '@salesforce/schema/Account.AnnualRevenue';
import EMPLOYEES_FIELD from '@salesforce/schema/Account.NumberOfEmployees';
import OWNER_NAME_FIELD from '@salesforce/schema/Account.Owner.Name';

const FIELDS = [
    INDUSTRY_FIELD,
    TYPE_FIELD,
    PHONE_FIELD,
    WEBSITE_FIELD,
    RATING_FIELD,
    REVENUE_FIELD,
    EMPLOYEES_FIELD,
    OWNER_NAME_FIELD
];

export default class PerfilContextual extends LightningElement {
    @api recordId;

    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    account;

    get isLoading() {
        return !this.account.data && !this.account.error;
    }

    get hasError() {
        return !!this.account.error;
    }

    get errorMessage() {
        return this.account.error?.body?.message;
    }

    get industry() {
        return getFieldValue(this.account.data, INDUSTRY_FIELD);
    }

    get type() {
        return getFieldValue(this.account.data, TYPE_FIELD);
    }

    get phone() {
        return getFieldValue(this.account.data, PHONE_FIELD);
    }

    get website() {
        return getFieldValue(this.account.data, WEBSITE_FIELD);
    }

    get rating() {
        return getFieldValue(this.account.data, RATING_FIELD);
    }

    get annualRevenue() {
        return getFieldValue(this.account.data, REVENUE_FIELD);
    }

    get numberOfEmployees() {
        return getFieldValue(this.account.data, EMPLOYEES_FIELD);
    }

    get ownerName() {
        return getFieldValue(this.account.data, OWNER_NAME_FIELD);
    }
}
