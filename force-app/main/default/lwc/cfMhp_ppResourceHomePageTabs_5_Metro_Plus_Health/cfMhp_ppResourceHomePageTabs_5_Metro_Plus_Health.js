import { FlexCardMixin } from "vlocity_ins/flexCardMixin";
    import {interpolateWithRegex, interpolateKeyValue, fetchCustomLabels, loadCssFromStaticResource } from "vlocity_ins/flexCardUtility";
    
          import { LightningElement, api, track } from "lwc";
          
          import pubsub from "vlocity_ins/pubsub";
          import { OmniscriptBaseMixin } from "vlocity_ins/omniscriptBaseMixin";
          import data from "./definition";
          
          import styleDef from "./styleDefinition";
              
          export default class cfMhp_ppResourceHomePageTabs_5_Metro_Plus_Health extends FlexCardMixin(OmniscriptBaseMixin(LightningElement)){
              @api debug;
              @api recordId;
              @api objectApiName;
              @track _omniSupportKey = 'cfMhp_ppResourceHomePageTabs_5_Metro_Plus_Health';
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
                
                
              }
              
              disconnectedCallback(){
                super.disconnectedCallback();
                    this.omniSaveState(this.records,this.omniSupportKey,true);
                    

                  this.unregisterEvents();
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
          eventupdatepolicy: this.handleEventAction.bind(this, data.events[0],0)
        };

        pubsub.register(`channelupdatepolicy`,this.pubsubEvent[0]);

        this.pubsubEvent[1] = {
          eventfaq: this.handleEventAction.bind(this, data.events[1],1)
        };

        pubsub.register(`channelfaq`,this.pubsubEvent[1]);

        this.pubsubEvent[2] = {
          eventupdateform: this.handleEventAction.bind(this, data.events[2],2)
        };

        pubsub.register(`channelupdateform`,this.pubsubEvent[2]);

        this.pubsubEvent[3] = {
          eventupdatenewbulletins: this.handleEventAction.bind(this, data.events[3],3)
        };

        pubsub.register(`channelupdatenewbulletins`,this.pubsubEvent[3]);

        this.pubsubEvent[4] = {
          eventupdatetraining: this.handleEventAction.bind(this, data.events[4],4)
        };

        pubsub.register(`channelupdatetraining`,this.pubsubEvent[4]);

        this.pubsubEvent[5] = {
          eventqualitytips: this.handleEventAction.bind(this, data.events[5],5)
        };

        pubsub.register(`channelqualitytips`,this.pubsubEvent[5]);

        this.pubsubEvent[6] = {
          eventupdatememberdoc: this.handleEventAction.bind(this, data.events[6],6)
        };

        pubsub.register(`channelupdatememberdoc`,this.pubsubEvent[6]);

              }

              unregisterEvents(){
                pubsub.unregister(`channelupdatepolicy`,this.pubsubEvent[0]);
pubsub.unregister(`channelfaq`,this.pubsubEvent[1]);
pubsub.unregister(`channelupdateform`,this.pubsubEvent[2]);
pubsub.unregister(`channelupdatenewbulletins`,this.pubsubEvent[3]);
pubsub.unregister(`channelupdatetraining`,this.pubsubEvent[4]);
pubsub.unregister(`channelqualitytips`,this.pubsubEvent[5]);
pubsub.unregister(`channelupdatememberdoc`,this.pubsubEvent[6]);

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