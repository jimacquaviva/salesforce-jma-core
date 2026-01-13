import { LightningElement, api } from 'lwc';
import fetchDataHelper from './fetchDataHelper';

export default class mhpDatatable extends LightningElement {
    @api records = [];
    pagesize = 20;

    // Columns to apply to data table
    columns = fetchDataHelper.columns;
  
    // On requested change of page size
    handlePageSizeChange(event) {

        var newPageSize = event.detail.value;

        if(newPageSize) {
            this.pagesize = newPageSize;
        }
    } 
}