import {
  LightningElement,
  api,
  track
} from 'lwc';
import {
  NavigationMixin
} from 'lightning/navigation';
import {
  OmniscriptBaseMixin
} from "vlocity_ins/omniscriptBaseMixin";
import pubsub from "vlocity_ins/pubsub";
export default class Mhp_bpVerificationPassedButtonLWC extends OmniscriptBaseMixin(NavigationMixin(LightningElement)) {
  //variables for dynamic label and url
  @api failButton;
  @api passButton;
  @api value;
  @api accId;
  @track isAccDOB = true;
  @track isAccMemID = true;
  @track isAccSSN = true;
  @track isName = true;
  @track isAddress = true;
  @track disableButton = true;
  connectedCallback() {
    //console.log('label --> ', this.failButton);
    //console.log('label --> ', this.passButton);
    //console.log('accId --> ', this.accId);
    try {
      // Calling a Method to Subscribe to pubsub Event
      this.registerPubSub();
    } catch (e) {}
  }

  registerPubSub() {

    try {
      // Declaring an Event
      this.handleEventObj = {
        checkButtonEnabled: this.handleEventAction.bind(this)
      };
      // Registering to checkButton channel and when the Event is raised the handleEventObj Method will be executed
      pubsub.register("checkButton", this.handleEventObj);

      this.handleEventObj1 = {
        data: this.handleEventAction1.bind(this)
      };
      pubsub.register("omniscript_action", this.handleEventObj1)

    } catch {}
  }

  handleEventAction(actionObj, index, event) {

    try {
      console.log("action data from FC ---> ", actionObj);
      if (actionObj.verifiedFrom == 'Provider') {
        console.log("Launched from Provider");
        if (actionObj.providerNameVerified == 'true' && (actionObj.NPIVerified == 'true' || actionObj.npiVerifiedByInteraction == 'true')) {
          this.disableButton = false;
        } else {
          this.disableButton = true;
        }
      } else if (actionObj.verifiedFrom == 'Facility') {
        console.log("Launched from Facility");
        if (actionObj.providerNameVerified == 'true' && (actionObj.NPIVerified == 'true' || actionObj.npiVerifiedByInteraction == 'true') && (actionObj.taxIdVerified == 'true' || actionObj.taxIdVerifiedByInteraction == 'true')) {
          this.disableButton = false;
        } else {
          this.disableButton = true;
        }

      } else {

        // conditions to check the member details are verified or not
        if (actionObj.interactionId != null) {
          console.log("The customer interaction Id -------> ", actionObj.interactionId);
          if ((actionObj.IsTDobVerified == 'true' || actionObj.IsTDobVerified == true) && actionObj.IsDobVerified == 'true') {
            this.isAccDOB = false;
            console.log("IsAccDOB ---> ", this.isAccDOB);
          } else {
            this.isAccDOB = true;
          }
          if ((actionObj.IsTMemIdVerified == 'true' || actionObj.IsTMemIdVerified == true) && actionObj.IsMemIdVerified == 'true') {
            this.isAccMemID = false;
            console.log("isAccMemID ---> ", this.isAccMemID);
          } else {
            this.isAccMemID = true;
          }
          if ((actionObj.IsTssnVerified == 'true' || actionObj.IsTssnVerified == true) && actionObj.IsSSNVerified == 'true') {
            this.isAccSSN = false;
            console.log("isAccSSN ---> ", this.isAccSSN);
          } else {
            this.isAccSSN = true;
          }
          if (actionObj.IsNamedVerified == 'true' || actionObj.IsNamedVerified == true) {
            this.isName = false;
            console.log("isName ---> ", this.isName);
          } else {
            this.isName = true;
          }
          if (actionObj.IsAddVerified == 'true' || actionObj.IsAddVerified == true) {
            this.isAddress = false;
            console.log("isAddress ---> ", this.isAddress);
          } else {
            this.isAddress = true;
          }
        } else {
          console.log("No customer interaction Id -------> ");
          if (actionObj.IsDobVerified == 'true' || actionObj.IsDobVerified == true) {
            this.isAccDOB = false;
          } else {
            this.isAccDOB = true;
          }
          if (actionObj.IsMemIdVerified == 'true' || actionObj.IsMemIdVerified == true) {
            this.isAccMemID = false;
          } else {
            this.isAccMemID = true;
          }
          if (actionObj.IsSSNVerified == 'true' || actionObj.IsSSNVerified == true) {
            this.isAccSSN = false;
          } else {
            this.isAccSSN = true;
          }
          if (actionObj.IsNamedVerified == 'true' || actionObj.IsNamedVerified == true) {
            this.isName = false;
            console.log("isName ---> ", this.isName);
          } else {
            this.isName = true;
          }
          if (actionObj.IsAddVerified == 'true' || actionObj.IsAddVerified == true) {
            this.isAddress = false;
            console.log("isAddress ---> ", this.isAddress);
          } else {
            this.isAddress = true;
          }
        }

        // conditions to enable/disable the verification passed button
        if (this.isAccDOB == false || this.isAccMemID == false || this.isAccSSN == false || this.isName == false || this.isAddress == false) {
          if (this.isAccDOB == false && this.isAccMemID == false && this.isAccSSN == false) {
            this.disableButton = false;
          } else if (this.isAccSSN == false && this.isName == false && this.isAddress == false) {
            this.disableButton = false;
          } else if (this.isAccDOB == false && this.isName == false && this.isAddress == false) {
            this.disableButton = false;
          } else if (this.isAccMemID == false && this.isName == false && this.isAddress == false) {
            this.disableButton = false;
          } else if (this.isAccMemID == false && this.isName == false && this.isAccDOB == false) {
            this.disableButton = false;
          } else if (this.isAccMemID == false && this.isAddress == false && this.isAccDOB == false) {
            this.disableButton = false;
          } else if (this.isAccMemID == false && this.isName == false && this.isAccSSN == false) {
            this.disableButton = false;
          } else if (this.isAccMemID == false && this.isAddress == false && this.isAccSSN == false) {
            this.disableButton = false;
          } else if (this.isAccDOB == false && this.isName == false && this.isAccSSN == false) {
            this.disableButton = false;
          } else if (this.isAccDOB == false && this.isAddress == false && this.isAccSSN == false) {
            this.disableButton = false;
          } else {
            this.disableButton = true;
          }
        } else {
          this.disableButton = true;
        }
      }
    } catch {}
  }

  handleEventAction1(actionObj, index, event) {
    console.log("action data from OS ---> ", actionObj);
    if (actionObj.ISCallerIndentified == 'true' || actionObj.ISCallerIndentified == true) {
      if (actionObj.IsTDobVerified == 'true' || actionObj.IsTDobVerified == true || actionObj.IsDobVerified == 'true') {
        this.isAccDOB = false;
        console.log("IsAccDOB OS ---> ", this.isAccDOB);
      }
    } else {
      if (actionObj.IsTDobVerified == 'true' || actionObj.IsTDobVerified == true || actionObj.IsDobVerified == 'true') {
        this.isAccDOB = false;
        console.log("IsAccDOB OS -----> ", this.isAccDOB);
      } else {
        this.isAccDOB = true;
      }
      // this.isAccDOB = true;
      console.log("Caller not identified, IsAccDOB OS ---> ", this.isAccDOB);
    }
    if (actionObj.ISCallerIndentified == 'true' || actionObj.ISCallerIndentified == true) {
      if (actionObj.IsTMemIdVerified == 'true' || actionObj.IsTMemIdVerified == true || actionObj.IsMemIdVerified == 'true') {
        this.isAccMemID = false;
        console.log("isAccMemID OS ---> ", this.isAccMemID);
      }
    } else {
      if (actionObj.IsTMemIdVerified == 'true' || actionObj.IsTMemIdVerified == true || actionObj.IsMemIdVerified == 'true') {
        this.isAccMemID = false;
        console.log("isAccMemID OS ------> ", this.isAccMemID);
      } else {
        this.isAccMemID = true;
      }
      //this.isAccMemID = true;
      console.log("Caller not identified, isAccMemID OS ---> ", this.isAccMemID);
    }
    if (actionObj.ISCallerIndentified == 'true' || actionObj.ISCallerIndentified == true) {
      if (actionObj.IsTssnVerified == 'true' || actionObj.IsTssnVerified == true || actionObj.IsSSNVerified == 'true') {
        this.isAccSSN = false;
        console.log("isAccSSN OS ---> ", this.isAccSSN);
      }
    } else {
      if (actionObj.IsTssnVerified == 'true' || actionObj.IsTssnVerified == true || actionObj.IsSSNVerified == 'true') {
        this.isAccSSN = false;
        console.log("isAccSSN OS ------> ", this.isAccSSN);
      } else {
        this.isAccSSN = true;
      }
      // this.isAccSSN = true;
      console.log("Caller not identified, isAccSSN OS ---> ", this.isAccSSN);
    }

    if (this.isAccDOB == false || this.isAccMemID == false || this.isAccSSN == false || this.isName == false || this.isAddress == false) {
      if (this.isAccDOB == false && this.isAccMemID == false && this.isAccSSN == false) {
        this.disableButton = false;
      } else if (this.isAccSSN == false && this.isName == false && this.isAddress == false) {
        this.disableButton = false;
      } else {
        this.disableButton = true;
      }
    } else {
      this.disableButton = true;
    }

  }

  navigateToAccountRecordPage() {
    this.omniNextStep();
    // console.log('function called --> ');
    // Navigate to the Account record page
    this[NavigationMixin.Navigate]({
      type: 'standard__recordPage',
      attributes: {
        // recordId: '0012g00000fGZswAAG',
        recordId: this.accId,
        objectApiName: 'Account',
        actionName: 'view',
      },
    });
  }

  passButtonClicked() {

    this.omniApplyCallResp({
      clikedButton: true

    });
    this.omniNextStep();
    console.log('pass button function called --> ');
    // Navigate to the Account record page
    this[NavigationMixin.Navigate]({
      type: 'standard__recordPage',
      attributes: {
        // recordId: '0012g00000fGZswAAG',
        recordId: this.accId,
        objectApiName: 'Account',
        actionName: 'view',
      },
    });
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
      pubsub.unregister("checkButton", this.handleEventObj);
      pubsub.unregister("omniscript_action", this.handleEventObj1);
    } catch (e) {}
  }
}