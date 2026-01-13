import { LightningElement, api } from 'lwc';
import pubsub from 'vlocity_ins/pubsub';
export default class iFramePlaceHolder extends LightningElement {

   @api url;
   
   @api startupUrl;  // make this public so can set it from the flex card property with same name

    loading = true;

 

    /**
     * show loading spinner while iFrame content loads
     */
    connectedCallback() {
        this.loading = true;
        console.log('Entering 3');

        // flexcare channelname = iFramePlayground  event name = data
        pubsub.register('iFramePlayground', {
            data: this.renderedCallbackRefresh.bind(this),
          }
        ); 

    }


    renderedCallbackRefresh(data){
        
        console.log('Entering 4');
        console.log('Entering renderedCallbackRefresh');
        this.loading = false;
    
        try{
            this.url = data.url;  
            console.log('url= ', this.url)              
        }catch(err){
           console.log(JSON.stringify(data));
        } 
      
     
     //   const spinnerContainer = this.template.querySelector('.slds-spinner_container');
        const containerElem = this.template.querySelector('.iframe-container');

        console.log('Entering 5');
        // remove the iframe, then we'll add it again
        try {
        containerElem.childNodes[0].remove();
        }
        catch {
            console.log('remove error');
        }

        console.log('Entering 6');
               
        const iframe = document.createElement('iframe');

        // onload() before setting 'src'
        iframe.onload = function() {
            console.log('Entering  iframe.onload');
          
  //          spinnerContainer.classList.add("slds-hide"); // hide spinner
        };

        iframe.src = this.url; // iFrame src; add this URL to CSP
        iframe.id = 'iframe-1';
        iframe.width = '100%';
        iframe.setAttribute('frameborder', '0');
       
        containerElem.appendChild(iframe); // add iFrame to DOM
    }


    /**
     * create iFrame and add to DOM
     */


       renderedCallback(){

        return;

        console.log('Entering 1');

        console.log('Entering renderedCallback');


        console.log('startupUrl ' + this.startupUrl);

        this.loading = false;

        console.log('Entering 2');

      

        try{
        this.url = this.startupUrl;

            console.log('url= ', this.url)              
        }catch(err){
           console.log('renderedCallback cant resolve url   ... ' + JSON.stringify(data));
        } 
       
       
     
           
      
        const spinnerContainer = this.template.querySelector('.slds-spinner_container');
        const containerElem = this.template.querySelector('.iframe-container');
    
        const iframe = document.createElement('iframe');

            // onload() before setting 'src'
            iframe.onload = function() {
             //    spinnerContainer.classList.add("slds-hide"); // hide spinner
            };
            iframe.src = this.url; // iFrame src; add this URL to CSP
            iframe.id = 'iframe-1';
            iframe.width = '100%';
            iframe.setAttribute('frameborder', '0');
    
            containerElem.appendChild(iframe); // add iFrame to DOM

    }

    
}