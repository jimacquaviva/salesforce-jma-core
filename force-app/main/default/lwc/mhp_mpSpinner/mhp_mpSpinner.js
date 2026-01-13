import {
    LightningElement
} from 'lwc';
import pubsub from "vlocity_ins/pubsub";
export default class Mhp_mpSpinner extends LightningElement {


    showSpinner = false;

    connectedCallback() {

        try {
            // Calling a Method to Subscribe to pubsub Event
            this.registerPubSub();
        } catch (e) {}
    }


    registerPubSub() {
        try {

            this.handleEventSpinner = {
                showSpinnerEvent: this.handleEventAction.bind(this)
            };
            // Registering to Pubsub channel and when the Event is raised the handleEventObj Method to show spinner
            pubsub.register("showSpinnerChannel", this.handleEventSpinner);

        } catch {}
    }

    //  Method to Call New window for Recurring Payment URL.
    handleEventAction(actionObj, index, event) {
        this.showSpinner = true;
    }

}