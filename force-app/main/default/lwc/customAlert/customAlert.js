import { LightningElement, api } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';

export default class customAlert extends OmniscriptBaseMixin(LightningElement) {
    @api variation;
    @api icon;
    @api message;
    @api url;
    @api dismissible;
}