import { LightningElement } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_ins/omniscriptBaseMixin';
import OmniscriptBaseAction from 'vlocity_ins/omniscriptBaseAction';
import OmniscriptIpAction from 'vlocity_ins/omniscriptIpAction';
import pubsub from 'vlocity_ins/pubsub';


export default class MhpIPActionOverride extends OmniscriptBaseMixin(LightningElement) {

    handleSearch(){
        console.log('test ##');
        pubsub.fire("refreshflexcard", "data", { 
            value: ''
       });

    }  
}