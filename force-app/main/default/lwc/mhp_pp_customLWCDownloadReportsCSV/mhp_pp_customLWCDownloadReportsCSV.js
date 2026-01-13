import {LightningElement,api} from 'lwc';
import { OmniscriptActionCommonUtil} from "vlocity_ins/omniscriptActionUtils";
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class mhp_pp_customLWCDownloadReportsCSV extends LightningElement {
    @api reportsData;
    @api asOfDate;
    @api backSixMonths;
    @api loggedAccountId;
    @api Profile;
    @api recordLength;
    showSpinner = false;
    data = [];
    @api Count;
    connectedCallback() {}

    downloadCSVFile() {
        //Assigning the sample data. once datasourse is confirmed will update this by new datasource 
          try {
            // showing the spinner.
            this.showSpinner = true;
            // Creating input to Integration Procedure
            let input = {
                asOfDate: this.asOfDate,
                backSixMonths:this.backSixMonths,
                userAccountId:this.loggedAccountId,
                Profile:this.Profile,
                recordCount: 700
              };
  
            // Creating new OmniscriptActionCommonUtil to call the IP
            let omniUtils = new OmniscriptActionCommonUtil();
            // Creating the required Parameters for calling an IP from the LWC
            const params = {
              input: JSON.stringify(input),
              sClassName: "vlocity_ins.IntegrationProcedureService",
              sMethodName: "mhpIP_GetReportsDataPP",
              options: "{}"
            };
      
            // Calling an IP
            omniUtils
              .executeAction(params, null, this, null, null)
              .then(response => {
                let tempResponse = JSON.parse(JSON.stringify(response));
                this.data = tempResponse.result.IPResult.dataForCSV;
                this.Count = tempResponse.result.IPResult.counter;
                this.recordLength = this.data.length;
                  if(this.Count != 0){
                    if(this.Count <= 2){
                    let rowEnd = '\n';
                    let csvString = '';
                    // this set elminates the duplicates if have any duplicate keys
                    let rowData = new Set();

                    // getting keys from data
                    this.data.forEach(function (record) {
                        Object.keys(record).forEach(function (key) {
                            rowData.add(key);
                        });
                    });

                    // Array.from() method returns an Array object from any object with a length property or an iterable object.
                    rowData = Array.from(rowData);

                    // splitting using ','
                    csvString += rowData.join(',');
                    csvString += rowEnd;

                    // main for loop to get the data based on key value
                    for (let i = 0; i < this.data.length; i++) {
                        let colValue = 0;

                        // validating keys in data
                        for (let key in rowData) {
                        
                            if (rowData.hasOwnProperty(key)) {
                            
                                // Key value 
                                // Ex: Id, Name
                                let rowKey = rowData[key];
                                // add , after every value except the first.
                                if (colValue > 0) {
                                    csvString += ',';
                                }
                                // If the column is undefined, it as blank in the CSV file.
                                let value = this.data[i][rowKey] === undefined ? '' : this.data[i][rowKey];
                                csvString += '"' + value + '"';
                                colValue++;
                            }
                        }
                        csvString += rowEnd;
                    }
                    // Creating anchor element to download
                    let downloadElement = document.createElement('a');

                    // This  encodeURI encodes special characters, except: , / ? : @ & = + $ # (Use encodeURIComponent() to encode these characters).
                    downloadElement.href = 'data:application/vnd.ms-excel,' + encodeURIComponent(csvString)
                    
                    downloadElement.target = '_self';
                    // CSV File Name
                    downloadElement.download = 'Member Roster Report.csv';
                    // below statement is required if you are using firefox browser
                    document.body.appendChild(downloadElement);
       
        // click() Javascript function to download CSV file
                    downloadElement.click();
                    const event = new ShowToastEvent({
                        title: '',
                        message: this.recordLength + " " +"Member Rosters are exported",
                    });
                    this.dispatchEvent(event);
                  }else {
                      const event = new ShowToastEvent({
                        title: '',
                        message: "You will receive an Email once Member Roster is downloaded",
                    });
                    this.dispatchEvent(event);
                  }
                }else {
                    const event = new ShowToastEvent({
                        title: '',
                        message: "No Member Roaster",
                    });
                    this.dispatchEvent(event);
                
                }   
                this.showSpinner = false;
            })
              .catch(error => {
                const event = new ShowToastEvent({
                  title: '',
                  message: "Time Out",
              });
              this.dispatchEvent(event);
                this.showSpinner = false;
              });
          } catch {}
        
    }

}