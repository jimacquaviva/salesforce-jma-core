import { LightningElement,api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { OmniscriptActionCommonUtil} from "vlocity_ins/omniscriptActionUtils";
import pubsub from 'vlocity_ins/pubsub';

export default class Mhp_convertBlobData extends LightningElement {
    @api records;
    b64Array;
    showSpinner = false;
    handleEventObj;

    connectedCallback() {
        try {
            // Calling a Method to Subscribe to pubsub Event
            this.registerPubSub();
          } catch (e) {}
    }
    // Method to Subscribe ViewEOP Pubsub channel and ViewEOPEvent
  registerPubSub() {

    try {
      // Declaring an Event
      this.handleEOBEventObj = {
        viewEOBEvent: this.handleEventAction.bind(this)
      };
      this.handleEOPEventObj = {
        viewEOPEvent: this.handleEventAction.bind(this)
      };
    
      // Registering to ViewEOP channel and when the Event is raised the handleEventObj Method will be executed
     pubsub.register("ViewEOB", this.handleEOBEventObj);
     pubsub.register("ViewEOP", this.handleEOPEventObj);
    } catch {}
  } 
    handleEventAction(actionObj, index, event) {
        let isEOB;
        let input;
        try {
          // showing the spinner.
          this.showSpinner = true;
          // Creating input to Integration Procedure
          if( actionObj.EOBfired == "true"){
                isEOB = true;
                input = {
                  memberNumber: actionObj.memberNumber,
                  claimNumber:actionObj.claimNumber,
                  LOB:actionObj.LOB
                };

          }else{
                input = {
                  ProviderId: actionObj.ProviderId,
                  claimNumber:actionObj.claimNumber,
                  LOB:actionObj.LOB
                };
                isEOB = false;
          }

          // Creating new OmniscriptActionCommonUtil to call the IP
          let omniUtils = new OmniscriptActionCommonUtil();
          // Creating the required Parameters for calling an IP from the LWC
          const params = {
            input: JSON.stringify(input),
            sClassName: "vlocity_ins.IntegrationProcedureService",
            sMethodName: isEOB ? "mhpIP_claimsExplanationOfBenefit":"mhpIP_claimsExplanationOfPayment",
            options: "{}"
          };
    
          // Calling an IP
          omniUtils
            .executeAction(params, null, this, null, null)
            .then(response => {
              let tempResponse = JSON.parse(JSON.stringify(response));
              
                if(tempResponse.result.IPResult.HTTPActionExplanationOfBenefit){
                    this.b64Array = tempResponse.result.IPResult.HTTPActionExplanationOfBenefit.BlobData;
                }else if(tempResponse.result.IPResult.HTTPActionExplanationOfPayment){

                    this.b64Array = tempResponse.result.IPResult.HTTPActionExplanationOfPayment.BlobData;
                } else {
                  this.b64Array = null
                }

                if(this.b64Array != null){
                    this.b64Array.forEach((b64)=>{
                        var a = document.createElement("a"); //Create <a>
                        a.href = "data:application/octet-stream;base64," + b64; //Image Base64 Goes here
                        a.download = isEOB ? "EOB.pdf":"EOP.pdf"; //File name Here
                        a.click();
                        
                    });
                }else {
                        const event = new ShowToastEvent({
                            title: '',
                            message: isEOB ? "No Explanation of Benefits available.":"No Explanation of Payments available.",
                        });
                        this.dispatchEvent(event);
                    
                }
                this.showSpinner = false;
            })
            .catch(error => {
              this.showSpinner = false;
            });
        } catch {}
      }
    disconnectedCallback() {

        try {
          // Calling a Method to UnSubscribe to pubsub Event
          this.unregisterEvents();
        } catch (e) {}
      }
      // Method to Unregister the pubsub.
      unregisterEvents() {
    
        try {
          pubsub.unregister("ViewEOB", this.handleEOBEventObj);
          pubsub.unregister("ViewEOP", this.handleEOPEventObj);
        } catch (e) {}
      }

}