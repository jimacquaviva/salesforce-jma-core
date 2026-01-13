import { LightningElement , track} from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';
export default class mhp_ppCustomLWCSubmitButtonOnOS extends OmniscriptBaseMixin(LightningElement) {
    @track isModalOpen = false;  
    connectedCallback() {}
    //function to launch the flow to next step
    handleNext(){
            this.omniNextStep();
    }
    //function to show the modal popup
    showPopUp(){
            this.isModalOpen = true;
    }
   //function to hide the modal popup
    hidePopUp(){
            this.isModalOpen = false;
    }
}