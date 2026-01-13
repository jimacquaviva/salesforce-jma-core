import { LightningElement, api, track} from 'lwc';
import pubsub from "vlocity_ins/pubsub";
import { OmniscriptBaseMixin } from "vlocity_ins/omniscriptBaseMixin";

export default class guestUrlPdfDownloadUrl extends OmniscriptBaseMixin(LightningElement){ 
   _clmpdfconversionforguestusersdone ='clmpdfconversionforguestusersdone'; 
    
   connectedCallback() {      
        //Register the event for Guest User PDF Conversion
        this.registerPubSub();
        
    }
    registerPubSub() {
        pubsub.register(this._clmpdfconversionforguestusersdone, {
            data: this.handleGuestUsersPdfConversionEvent.bind(this)
        });
    }
    handleGuestUsersPdfConversionEvent(event) {
        let guestUrlPdfDownloadUrl = event;
        console.log(guestUrlPdfDownloadUrl);
        this.omniApplyCallResp({'guestUserPDFUrl':guestUrlPdfDownloadUrl});
      }
}