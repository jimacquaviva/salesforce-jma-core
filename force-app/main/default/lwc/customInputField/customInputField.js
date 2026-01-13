import { LightningElement, api, track } from 'lwc';

export default class customInputField extends LightningElement {
    // create attributes to be configurable on FlexCard
    @api type;
    @api label;
    @api placeHolder = "Type here...";
    @api required;
    // @api maxLength;
    // @api minLength;
    testMessage = "Hello, World";

    handlerOnchange(event) {    
        console.log("Test: ", event.detail);
        // this.testMessage = event.detail.value[0];    
    //    this.testMessage = JSON.parse(event);
    }
}