import OmniscriptSaveForLaterAcknowledge from 'vlocity_ins/omniscriptSaveForLaterAcknowledge';
import tmpl from './customSflAcknowledge.html';
import { NavigationMixin } from 'lightning/navigation';
import { CurrentPageReference } from 'lightning/navigation';
import {wire} from 'lwc';
export default class CustomSflAcknowledge extends (NavigationMixin(OmniscriptSaveForLaterAcknowledge)) {
    
    render() {
        return tmpl;
    }
    currentPageReference = null; 
    urlStateParameters = null;
 
    /* Params from Url */
    urlId = null;
 
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        console.log('Enter1',currentPageReference);
       if (currentPageReference) {
          this.urlStateParameters = currentPageReference.state;
		  if(this.urlStateParameters.c__ContextId!=null){
		  this.urlId = this.urlStateParameters.c__ContextId;  
		  }
		  else{
		  this.urlId = this.urlStateParameters.ContextId;
		  }
          console.log('urlparamsd',this.urlStateParameters);
             
          console.log('urlparamsurlidd',this.urlId);

  }
    }

    renderedCallback(){
        const config = {
            type: "standard__recordPage",
            attributes: {
              recordId: this.urlId,
              objectApiName: "Lead",
              actionName: "view"
            }
          };
          this[NavigationMixin.Navigate](config, true);
    }
}