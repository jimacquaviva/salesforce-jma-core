import { LightningElement, api } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';
import pubsub from 'vlocity_ins/pubsub';

export default class customCheckBox extends OmniscriptBaseMixin(LightningElement) {
    // Configurable in Flexcard attributes
    @api label;
    @api type;
    @api checked;
    @api customStyle;

    connectedCallback() {
    }

    eventHandler(event) {
        this.checked = true;
        // set up pubsub to event listner on flexcard 
        pubsub.fire("customchk", "eventchk");
    }
}