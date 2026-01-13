// This LWC is created to verify if the selected PCP is available in salesforce or not and to navigate it to next step of OS 
// else to display an error message when the selected PCP is not available. 
import {LightningElement} from "lwc";
import pubsub from "vlocity_ins/pubsub";
import {OmniscriptBaseMixin} from "vlocity_ins/omniscriptBaseMixin";
import {OmniscriptActionCommonUtil} from "vlocity_ins/omniscriptActionUtils";
  
export default class Mhp_bpSubmitNewPCPDetails extends OmniscriptBaseMixin(LightningElement) {
  
    showSpinner = false;
    handleEventObj;
  
    connectedCallback() {
  
      try {
        // Calling a Method to Subscribe to pubsub Event
        this.registerPubSub();
      } catch (e) {}
    }
    // Method to Subscribe SelectNewPCP Pubsub channel and SelectNewPCPEvent Event
    registerPubSub() {
  
      try {
        // Declaring an Event
        this.handleEventObj = {
          SelectNewPCPEvent: this.handleEventAction.bind(this)
        };
        // Registering to SelectNewPCP channel and when the Event is raised the handleEventObj Method will be executed
        pubsub.register("SelectNewPCP", this.handleEventObj);
      } catch {}
    }
  
    // This method will be executed when the selected pubsub is fired.
    handleEventAction(actionObj, index, event) {
      console.log("event data from child OS : ", actionObj);
  
      try {
        // showing the spinner.
        this.showSpinner = true;
        // Creating input to Integration Procedure
        let input = {
          providerId: actionObj.PRID
        };
        // Creating new OmniscriptActionCommonUtil to call the IP
        let omniUtils = new OmniscriptActionCommonUtil();
        // Creating the required Parameters for calling an IP from the LWC
        const params = {
          input: JSON.stringify(input),
          sClassName: "vlocity_ins.IntegrationProcedureService",
          sMethodName: "mhp_IP_getProviderDetails",
          options: "{}"
        };
  
        // Calling an IP
        omniUtils
          .executeAction(params, null, this, null, null)
          .then(response => {
  
            let tempResponse = JSON.parse(JSON.stringify(response));
            // checking if the provider is available in the Salesforce Org or not
            if (!tempResponse.result.IPResult.hasOwnProperty("AccountId")) {
  
              this.showSpinner = false;
              // If the Provider is not available then a new event is fired which is subscribed in Flex card where an error message is displayed.
              pubsub.fire("noProvider", "noProviderEvent", {
                selectedProviderId: actionObj.ProviderID
              });
  
            }
            // If the Provider is available then sending the required JSON to the OmniScript and navigate to the next step in OS
            else {
              if(actionObj.FormType == "Short Form"){
                this.omniApplyCallResp({
                  StepSelectNewPCP: actionObj,
                  selectedAccountId: tempResponse.result.IPResult.AccountId,
                  NewPCPContactId: tempResponse.result.IPResult.NewPCPContactId,
                  // added as part of Broker Portal story number 11357
                ProvFirstName: tempResponse.result.IPResult.ProFirstName,
                ProvLastName: tempResponse.result.IPResult.ProLastName
                });
              }

              else{
              this.omniApplyCallResp({
                StepNewPCP: actionObj,
                selectedAccountId: tempResponse.result.IPResult.AccountId,
                NewPCPContactId: tempResponse.result.IPResult.NewPCPContactId,
                // added as part of Broker Portal story number 11357
              ProvFirstName: tempResponse.result.IPResult.ProFirstName,
              ProvLastName: tempResponse.result.IPResult.ProLastName
              });
            }
              this.omniApplyCallResp({
                myZipCode: actionObj.ZipCode
  
              });
  
              this.showSpinner = false;
              // Moving to Next step on the OS
              this.omniNextStep();
  
            }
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
        pubsub.unregister("SelectNewPCP", this.handleEventObj);
      } catch (e) {}
    }
  }