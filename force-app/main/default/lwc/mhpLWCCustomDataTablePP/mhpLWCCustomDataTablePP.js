import { LightningElement,api } from 'lwc';
import {OmniscriptBaseMixin} from 'vlocity_ins/omniscriptBaseMixin';

export default class MhpLWCCustomDataTablePP extends OmniscriptBaseMixin(LightningElement) {
  
    @api columns;
    @api tableData;
    @api pageSize;
    
    connectedCallback(){
        this.getDataFunction();
    }
    
    getDataFunction(){
        console.log("test",JSON.parse(this.omniJsonDataStr));
        this.columns = JSON.parse(this.omniJsonDataStr);  
    }

}