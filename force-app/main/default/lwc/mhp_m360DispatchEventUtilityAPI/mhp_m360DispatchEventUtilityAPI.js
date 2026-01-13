import {
    LightningElement
} from 'lwc';

export default class Mhp_m360DispatchEventUtilityAPI extends LightningElement {


    connectedCallback() {
        try {


            // console.log('Inside Connected Callback ----');
            //Dispatch the event to get it in GrandParent Aura Component
            const selectEvent = new CustomEvent('utilitybarclose', {
                bubbles: true,
                composed: true
            });
            this.dispatchEvent(selectEvent);
        } catch (error) {
            console.log('Cannot dispatch Eve', error);
        }
    }

}