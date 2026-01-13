import { LightningElement } from 'lwc';
import {
    loadScript,
    loadStyle
} from 'lightning/platformResourceLoader';
import INTERQUAL from '@salesforce/resourceUrl/InterQualLibrary';
export default class interQualLWC extends LightningElement {
      
      renderedCallback() {
        // Call omniUpdateDataJson to update the omniscript
        // this.omniUpdateDataJson({'key':'value'});
        loadScript(this, INTERQUAL).then(() => {
            //this is the name of the function that’s present
            //in the uploaded static resource.
            console.log("loaded");
      }
        )}
    
    }