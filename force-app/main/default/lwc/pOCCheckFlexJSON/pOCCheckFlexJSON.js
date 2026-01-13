import { api } from 'lwc';
import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin'; 
import DataTable from "vlocity_ins/dataTable";
import template from "./pOCCheckFlexJSON.html";

    export default class POCCheckFlexJSON extends OmniscriptBaseMixin(DataTable) {

        @api columns;
        @api values;
        
        @api
        get TableData() {
            return this._TableData;
        }
    
        set TableData(value) {
            console.log(' Value', JSON.parse(JSON.stringify(value)));
            var tempData = JSON.parse(JSON.stringify(value));
            this.columns =tempData[0].columnNode;
            this._TableData = tempData[0].values;
            this.values = tempData[0].values;
        }

        render() {
            return template;
        }

    }