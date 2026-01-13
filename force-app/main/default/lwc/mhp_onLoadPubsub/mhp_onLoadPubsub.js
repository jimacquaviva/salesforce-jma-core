import { LightningElement,api } from 'lwc';
import pubsub from 'vlocity_ins/pubsub';

export default class Mhp_onLoadPubsub extends LightningElement {

    @api records;

    connectedCallback() {

        this.firePubsub();
        try {
            // Calling a Method to Subscribe to pubsub Event
            this.registerPubSub();
        } catch (e) {}
    }

    firePubsub() {
        pubsub.fire("customChannelName", "CustomEventName", {});
    }

    registerPubSub() {

        try {
            // Declaring an Event
            this.handleUpdatePage = {
                uploadPageEvent: this.handleEventAction.bind(this)
            };
        
            // Registering to  channel and when the Event is raised the handleEventObj Method will be executed
            pubsub.register("reloadPage", this.handleUpdatePage);
        } catch {}
    } 

    handleEventAction(actionObj, index, event) {
        window.location.reload();
    }
}