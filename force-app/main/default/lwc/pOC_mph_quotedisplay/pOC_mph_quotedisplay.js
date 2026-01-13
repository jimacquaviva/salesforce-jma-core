import { LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
export default class pOC_mph_quotedisplay extends NavigationMixin(LightningElement) {
    handleClick() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
            name: 'Find_quote__c',
            },
        });
    }

    handleClick1() {
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: {
            name: 'Generate_Quote__c',
            },
        });
    }
}