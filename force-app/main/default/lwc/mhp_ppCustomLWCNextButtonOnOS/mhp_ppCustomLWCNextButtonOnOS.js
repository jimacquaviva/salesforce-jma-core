import { LightningElement } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';
export default class mhp_ppCustomLWCNextButtonOnOS extends OmniscriptBaseMixin(LightningElement) {
      
    connectedCallback() {}
    //function to launch the flow to next step
    handleNext(){
            this.omniNextStep();
    }
      
}