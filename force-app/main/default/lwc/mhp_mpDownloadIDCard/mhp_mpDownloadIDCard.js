import {
    LightningElement
} from 'lwc';
import pubsub from "vlocity_ins/pubsub";
export default class Mhp_mpDownloadIDCard extends LightningElement {

    connectedCallback() {

        try {
            // Calling a Method to Subscribe to pubsub Event
            this.registerPubSub();
        } catch (e) {}
    }

    registerPubSub() {

        try {
            // Declaring an Event
            this.handleEventObj = {
                DownloadIDCardEvent: this.handleEventAction.bind(this)
            };
            // Registering to DownloadIDCard channel and when the Event is raised the handleEventObj Method will be executed
            pubsub.register("DownloadIDCard", this.handleEventObj);
        } catch {}
    }

    handleEventAction(actionObj, index, event) {

        try {

            var link = document.createElement('a');
            link.href = url;
            link.download = 'file.pdf';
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
            pubsub.unregister("DownloadIDCard", this.handleEventObj);
        } catch (e) {}
    }

}