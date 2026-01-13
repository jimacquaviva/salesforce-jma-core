import { LightningElement, api } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';

export default class customStatusIndicator extends OmniscriptBaseMixin(LightningElement) {
    @api records;
    currentStep;

    connectedCallback() {
        var tempRecord = JSON.parse(JSON.stringify(this.records));
           //console.log('tempRecord -->', tempRecord) ;
            // Set Current Step to first index of the array (records.currentStep)
        this.currentStep = tempRecord[0].currentStep; 
    }
}