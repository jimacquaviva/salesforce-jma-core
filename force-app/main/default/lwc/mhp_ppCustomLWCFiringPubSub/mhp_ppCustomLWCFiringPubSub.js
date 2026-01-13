import {
    LightningElement,
    api
} from 'lwc';
import pubsub from 'vlocity_ins/pubsub';
export default class mhp_ppCustomLWCFiringPubSub extends LightningElement {
    //attribute passed from 
    @api attrFromFlex;
    connectedCallback() {
        this.getRecords();
    }
    getRecords() {
        //parsing the data sent from Flexcard.
        let tempRecordcount = JSON.parse(JSON.stringify(this.attrFromFlex));
        if (tempRecordcount[0].NullCheck == "Yes") {
            //firing pubsub only when the flexcard loads for first time on launch.
            pubsub.fire("toreloadflexcard", "customeventname", {});
        }
    }
}