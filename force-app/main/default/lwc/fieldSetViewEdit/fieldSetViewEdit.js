import {LightningElement, api, track} from 'lwc';
import {loadStyle} from 'lightning/platformResourceLoader';
import fieldSetViewEditCss from '@salesforce/resourceUrl/fieldSetViewEdit';
import getFieldsGroupedBySObject from '@salesforce/apex/FieldSetViewEditController.getFieldsGroupedBySObject';
import getFieldsGroupedBySObjectOnRelated from '@salesforce/apex/FieldSetViewEditController.getFieldsGroupedBySObjectOnRelated';

export default class FieldSetViewEdit extends LightningElement {
    @api objectApiName;
    @api recordId;

    @api title;
    @api fieldSetName;
    @api relatedLookupField;
    @api numberOfColumns = 2;
    @api isReadOnly;

    @track inEdit = false;
    @track tables = [];
    @track showLabels = false;

    @track componentErrorMessage = '';
    @track editErrorMessage = '';

    @track formsToSave = [];
    @track saving = false;

    get hasComponentError() {
        return !!this.componentErrorMessage;
    }

    get hasEditError() {
        return !!this.editErrorMessage;
    }

    get tableColumnClass() {
        return 'slds-col slds-size_1-of-' + this.numberOfColumns;
    }

    handleEdit() {
        if (!this.isReadOnly) this.toEdit();
    }

    handleError(event) {
        this.formsToSave = [];
        event.preventDefault();
        event.stopImmediatePropagation();
        this.editErrorMessage = !event.detail.detail ? 'There was a problem saving your record. Please contact your admin if this issue persists.' : event.detail.detail;
        this.saving = false;
    }

    handleReset() {
        const inputFields = this.template.querySelectorAll('lightning-input-field');
        for (const field of inputFields) {
            field.reset();
        }

        this.toView();
    }

    handleSave() {
        this.resetEditError();
        this.formsToSave = Array.from(this.template.querySelectorAll('lightning-record-edit-form'));
        this.saving = true;
        this.saveNextForm();
    }

    handleSuccess() {
        this.saveNextForm();
    }

    async loadCss() {
        try {
            await loadStyle(this, fieldSetViewEditCss);
        } catch (e) {
            console.error(e);
        }
    }

    async loadTables() {
        try {
            this.tables = JSON.parse(!!this.relatedLookupField && this.relatedLookupField !== 'No Parent' ? await getFieldsGroupedBySObjectOnRelated({
                recordId: this.recordId,
                fieldSetName: this.fieldSetName,
                sObjectName: this.objectApiName,
                relatedSObjectName: this.relatedLookupField
            }) : await getFieldsGroupedBySObject({
                recordId: this.recordId,
                fieldSetName: this.fieldSetName,
                sObjectName: this.objectApiName
            }));

            // Remove lookup tables who are not yet created.
            this.tables = this.tables.filter(table => !!table.recordId);

            // Sort current record to front of tables
            this.tables.sort((x, y) => {
                if (this.relatedLookupField == null ? x.objectApiName === this.objectApiName && x.recordId === this.recordId : x.objectApiName === this.relatedLookupField) return -1;
                if (this.relatedLookupField == null ? y.objectApiName === this.objectApiName && y.recordId === this.recordId : y.objectApiName === this.relatedLookupField) return 1;
                return 0;
            });

            this.showLabels = this.tables.length > 1;
        } catch (e) {
            this.componentErrorMessage = !e.body.message ? 'There was a problem loading your record. Please contact your admin to resolve this issue.' : e.body.message;
        }
    }

    resetEditError() {
        this.editErrorMessage = '';
    }

    saveNextForm() {
        if (this.formsToSave.length > 0) {
            const form = this.formsToSave.shift();
            form.submit();
        } else {
            this.toView();
        }
    }

    toView() {
        this.resetEditError();
        this.saving = false;
        this.inEdit = false;
    }

    toEdit() {
        this.inEdit = true;
    }

    connectedCallback() {
        this.loadCss();
        this.loadTables();
    }
}