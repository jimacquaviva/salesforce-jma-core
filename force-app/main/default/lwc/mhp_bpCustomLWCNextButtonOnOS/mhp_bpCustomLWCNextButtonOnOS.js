import { LightningElement, api } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';
export default class Mhp_bpCustomLWCNextButtonOnOS extends OmniscriptBaseMixin(LightningElement) {
    @api buttonLabel;
    connectedCallback() {
        //console.log("buttonLabel --->", this.buttonLabel);
    }
    //function to launch the flow to next step
    handleNext(){
           this.omniNextStep();
           
    }
      
}