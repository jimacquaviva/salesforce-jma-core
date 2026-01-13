import { LightningElement } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';
export default class Mhp_bpCustomLWCPreviousButtonOnOS extends OmniscriptBaseMixin(LightningElement) {
      
    connectedCallback() {}
    //function to launch the flow to previous step
    handlePrevious(){
           this.omniPrevStep();
    }
      
}