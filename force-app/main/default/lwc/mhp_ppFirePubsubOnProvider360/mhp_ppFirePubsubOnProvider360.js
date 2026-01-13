import { LightningElement,api } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';
import pubsub from "vlocity_ins/pubsub";
export default class mhp_ppFirePubsubOnProvider360 extends OmniscriptBaseMixin(LightningElement) {
      @api fromOS;
      connectedCallback() {
        //pubsub.fire("toReloadCard","event", {});
        var omniJsonData = this.omniJsonData;
        var testVar = this.fromOS;
        console.log('testing **',omniJsonData, testVar)
      }
    
    }