import {
    LightningElement
} from 'lwc';
import pubsub from "vlocity_ins/pubsub";
export default class Mhp_mpPrintIdCard extends LightningElement {




    connectedCallback() {

        try {
            // Calling a Method to Subscribe to pubsub Event
            setTimeout(function () {

                window.print();

            }, 1000);

            this.registerPubSub();
        } catch (e) {}
    }
    registerPubSub() {

        try {
            // Declaring an Event
            this.handleEventObj = {
                printIdCardEvent: this.handleEventAction.bind(this)
            };
            // Registering to SelectNewPCP channel and when the Event is raised the handleEventObj Method will be executed
            pubsub.register("printIdCard", this.handleEventObj);
        } catch {}
    }


    // This method will be executed when the selected pubsub is fired.
    handleEventAction(actionObj, index, event) {
        console.log('Opening Dialouge box to print')
        try {
            window.print();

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
            pubsub.unregister("printIdCard", this.handleEventObj);
        } catch (e) {}
    }


}