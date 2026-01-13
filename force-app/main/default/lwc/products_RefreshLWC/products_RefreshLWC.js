import { LightningElement,track } from 'lwc';
//import { OmniscriptBaseMixin } from 'vlocity_cmt/omniscriptBaseMixin';
import {OmniscriptBaseMixin} from 'vlocity_ins/omniscriptBaseMixin';
export default class Products_RefreshLWC extends OmniscriptBaseMixin(LightningElement) {
    @track progress = 1000;
    loaded = false;
    renderedCallback(){
        this._interval = setInterval(() => {
            this.progress = this.progress;
            if ( this.progress === 1000 ) {
                this.loaded = true;
                var sslist = JSON.parse(this.omniJsonDataStr);
                sslist.updateLWC = true;
                this.omniApplyCallResp(sslist);
                clearInterval(this._interval);
            }
        }, this.progress);
    }
}