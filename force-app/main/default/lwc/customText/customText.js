import { LightningElement,api } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';

export default class customText extends OmniscriptBaseMixin(LightningElement) {
    @api label;
    @api iconName;
    @api size;
    @api altText;
    @api titleName;
    @api customStyle;
    @api records;

    connectedCallback() {
        // Call omniUpdateDataJson to update the omniscript
        // this.omniUpdateDataJson({'key':'value'});
    }

}