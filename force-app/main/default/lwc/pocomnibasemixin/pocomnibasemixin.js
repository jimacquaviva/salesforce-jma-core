import {
    LightningElement,
    api,
    track
} from 'lwc';
import {
    OmniscriptBaseMixin
} from "vlocity_ins/omniscriptBaseMixin";
export default class Pocomnibasemixin extends OmniscriptBaseMixin(LightningElement) {

    myOsData;
    datevalue;
    inputText;
    isdatevalueEmpty = false;
    @api checkValidity() {
        return this.isdatevalueEmpty = this.datevalue != null ? true : false;
    }
    connectedCallback() {

        var omniJsonData = JSON.parse(this.omniJsonDataStr);
        console.log("Data from OS is ", omniJsonData)
        this.myOsData = omniJsonData

        let key = 'customLwcKey';
        const state = this.omniGetSaveState(key);
        console.log('retreived data ------', state);
        if (state) {
            this.datevalue = state.dateValue;
            this.inputText = state.textValue;

        }
    }

    sendDataToOS() {
        let myData = "myvalue" // any kind of data that is a string, object, number, etc
        this.omniUpdateDataJson(myData, aggregateOverride = true);
        let myData2 = "myvalue1234567"
        this.omniUpdateDataJson(myData2, aggregateOverride = true);

    }

    dateChangeFunc(eve) {
        this.datevalue = eve.target.value;
        console.log('date value on change is ', this.datevalue);
        this.isdatevalueEmpty = this.datevalue != null ? true : false;
    }

    handleNext() {
        this.sendDataToOS();
        debugger;
        console.log('Date Value is --------->', this.template.querySelector('[data-id="date"]').value);
        const allValid = [
            ...this.template.querySelectorAll('lightning-input'),
        ].reduce((validSoFar, inputCmp) => {
            inputCmp.reportValidity();
            return validSoFar && inputCmp.checkValidity();
        }, true);
        // console.log('api value is ', this.checkValidity());
        // if (this.checkValidity()){
        this.omniNextStep();
        this.omniNextStep();
        // }
        // this.omniNavigateTo(this.omniScriptHeaderDef.asIndex - 2);

    }
    onChangeCheckbox(eve) {


        // console.log('The checkbox value is ', eve.target.checked)
        // console.log('From Templete Query', this.template.querySelector('[data-id="checkbox"]').checked)
    }

    disconnectedCallback() {
        let mySaveState = {
            "dateValue": this.template.querySelector('[data-id="date"]').value,
            "textValue": this.template.querySelector('[data-id="text"]').value
        };

        console.log('Disconnected CallBack ---> ', mySaveState);
        let key = 'customLwcKey';
        let usePubSub = true;
        this.omniSaveState(mySaveState, key, usePubSub);
    }
}