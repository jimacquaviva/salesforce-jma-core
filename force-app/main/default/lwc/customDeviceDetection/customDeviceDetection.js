import { LightningElement } from 'lwc';
import FORM_FACTOR from '@salesforce/client/formFactor';

export default class customDeviceDetection extends LightningElement {

    connectedCallback() {
        console.log('The device form factor is: ' + FORM_FACTOR);
    }

    get message() {
        switch (FORM_FACTOR) {
            case 'Large':
                return 'You are on desktop';
            case 'Medium':
                return 'You are on tablet';
            case 'Small':
                return 'You are on mobile';
            default:
        }
    }

}