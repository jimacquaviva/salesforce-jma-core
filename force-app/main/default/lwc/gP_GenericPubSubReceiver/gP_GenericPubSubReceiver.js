import { LightningElement } from 'lwc';
import pubsub from 'vlocity_ins/pubsub';
import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';
import { OmniscriptActionCommonUtil } from 'vlocity_ins/omniscriptActionUtils';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from "lightning/navigation";

export default class gP_GenericPubSubReceiver extends OmniscriptBaseMixin(NavigationMixin(LightningElement)) {



    connectedCallback() {
  
        pubsub.register('generic_card', {
            data: this.handleOmniAction.bind(this),
        }); 
    }
    //Pubsub Call back action   flexcard event name = data
    handleOmniAction(data) {  
        
        let result = data;
        if(result.reload == "true"){
            console.log('reload received'); 
            this.handleReload();
        }
        console.log('in handleOmniAction');    
   
        this.omniApplyCallResp(data);
         
    }
    
    handleReload(){        
        window.location.reload();
    }


    
}
/******************************************************************
*                 -- GP_GenericPubSubReceiver --
Author: Metroplus Blue Team 
Desc: This PubSub Handler receives an event name data and passes back any data it receives
Date Modified  8-30-22
********************************************************************/