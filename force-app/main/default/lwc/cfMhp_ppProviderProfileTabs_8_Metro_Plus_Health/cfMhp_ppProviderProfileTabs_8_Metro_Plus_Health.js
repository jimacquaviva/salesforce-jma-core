import { FlexCardMixin } from "vlocity_ins/flexCardMixin";
    import {interpolateWithRegex, interpolateKeyValue, fetchCustomLabels, loadCssFromStaticResource } from "vlocity_ins/flexCardUtility";
    
          import { LightningElement, api, track } from "lwc";
          import { loadStyle } from "lightning/platformResourceLoader";
          import pubsub from "vlocity_ins/pubsub";
          import { OmniscriptBaseMixin } from "vlocity_ins/omniscriptBaseMixin";
          import data from "./definition";
          
          import styleDef from "./styleDefinition";
              
          export default class cfMhp_ppProviderProfileTabs_8_Metro_Plus_Health extends FlexCardMixin(OmniscriptBaseMixin(LightningElement)){
              @api debug;
              @api recordId;
              @api objectApiName;
              @track _omniSupportKey = 'cfMhp_ppProviderProfileTabs_8_Metro_Plus_Health';
                  @api get omniSupportKey() {
                    return this._omniSupportKey;
                  }
                  set omniSupportKey(parentRecordKey) {
                    this._omniSupportKey = this._omniSupportKey  + '_' + parentRecordKey;
                  }
              @track record;
              

              _regexPattern = /\{([a-zA-Z.0-9_]+)\}/g; //for {} fields by default
              
              pubsubEvent = [];
              customEvent = [];
              
              connectedCallback() {
                super.connectedCallback();
                this.registerEvents();
                this.setStyleDefinition(styleDef);
                data.Session = {} //reinitialize on reload
                
                
                
                this.setDefinition(data);
                this.setAttribute(
                  "class",
                  "card-a7v2g0000008bcGAAQ"
                );
                this.getCommunityPrefix().then((result) => {
                  loadStyle(this, result +"/servlet/servlet.FileDownload?file=00P2g000002QEYIEA4").then(() =>{
                    //Loading Custom CSS.
                  })
                });
                
              }
              
              disconnectedCallback(){
                super.disconnectedCallback();
                    this.omniSaveState(this.records,this.omniSupportKey,true);
                    

                  this.unregisterEvents();
              }

              executeActionWithKeyboard(event) {
                event.keyCode != 13  || this.executeAction(event);
              }
                  
              executeAction(event) {
                let dataset = event.currentTarget.dataset;
                if (dataset && dataset.onchange === 'setValue' ) {
                  this.setValueOnToggle(event);
                }
                if(dataset && typeof dataset.actionIndex !== 'undefined') {
                  let actionIndex = dataset.actionIndex;
                  this.elementIndex = event.currentTarget && event.currentTarget.closest(".cf-vlocity-state") ? event.currentTarget.closest(".cf-vlocity-state").dataset.rindex : null;
                  if (this.records) {
                    this.record = this.records[this.elementIndex];
                  }
                  this.action = {};
                  this.action[actionIndex] = true;
                  this.template.querySelector('.execute-action').executeAction(event, this.card);
                }
                event.stopPropagation();
              }

              registerEvents() {
                
        this.pubsubEvent[0] = {
          updatelicensescertificationsdata: this.handleEventAction.bind(this, data.events[0],0)
        };

        pubsub.register(`updatelicensescertifications`,this.pubsubEvent[0]);

        this.pubsubEvent[1] = {
          updatecommunicationpreferencesdata: this.handleEventAction.bind(this, data.events[1],1)
        };

        pubsub.register(`updatecommunicationpreferences`,this.pubsubEvent[1]);

        this.pubsubEvent[2] = {
          updatehistorydata: this.handleEventAction.bind(this, data.events[2],2)
        };

        pubsub.register(`updatehistory`,this.pubsubEvent[2]);

        this.pubsubEvent[3] = {
          updatedetailsdata: this.handleEventAction.bind(this, data.events[3],3)
        };

        pubsub.register(`updatedetails`,this.pubsubEvent[3]);

        this.pubsubEvent[4] = {
          updatehospitalaffiliationsdata: this.handleEventAction.bind(this, data.events[4],4)
        };

        pubsub.register(`updatehospitalaffiliations`,this.pubsubEvent[4]);

              }

              unregisterEvents(){
                pubsub.unregister(`updatelicensescertifications`,this.pubsubEvent[0]);
pubsub.unregister(`updatecommunicationpreferences`,this.pubsubEvent[1]);
pubsub.unregister(`updatehistory`,this.pubsubEvent[2]);
pubsub.unregister(`updatedetails`,this.pubsubEvent[3]);
pubsub.unregister(`updatehospitalaffiliations`,this.pubsubEvent[4]);

              }
            
              renderedCallback() {
                super.renderedCallback();
                
              }

              handleEventAction(eventObj, eventIndex, event) {
                eventObj.actionList = eventObj.actionList || (eventObj.actionData ? [eventObj.actionData] : []);
                let stateIndex = 0;
                if (eventObj.eventtype === 'event' && event?.target){
                  if(this.elementIndex && event?.target?.classList.contains("execute-action")) {
                    stateIndex = this.elementIndex;
                  } else {
                    const stateElement = event.target.closest(".cf-vlocity-state")
                     ? event.target.closest(".cf-vlocity-state")
                     : null;
                    if (stateElement?.dataset.rindex) {
                    stateIndex = parseInt(stateElement.dataset.rindex, 10);
                    }
                  }
                }
                if(eventObj.actionList && eventObj.actionList.length > 0){
                  this.fireMultipleActionRecursively(eventObj, 0, null, eventIndex, event, stateIndex, data);
                }
              }
          }