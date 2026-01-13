import {
    LightningElement,
    api
} from 'lwc';
import {
    OmniscriptBaseMixin
} from 'vlocity_ins/omniscriptBaseMixin';
import pubsub from "vlocity_ins/pubsub";
export default class Mhp_mpCustomNextCancelButtonOnOS extends OmniscriptBaseMixin(LightningElement) {


    handleEventObj = {
        data: this.handleEventAction.bind(this)
    };
    @api firstButtonLabel;
    @api secondButtonLabel
    connectedCallback() {
        console.log("Connected Callback has been initiated");
        try {
            this.registerPubSub();
            // let origin = window.location.origin;
            // let path = origin + "/resource/hideCancelButton";
            // loadStyle(this, path);
        } catch (e) {
            console.log("got an error ", e);
        }
    }



    //function to launch the flow to next step
    handleNext() {
        this.omniNextStep();
    }
    handleCancel() {
        pubsub.fire('omniscript_action', this.handleEventObj)
    }

}