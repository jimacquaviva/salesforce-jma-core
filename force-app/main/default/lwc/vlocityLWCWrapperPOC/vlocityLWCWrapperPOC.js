import { LightningElement, track, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

export default class vlocityLWCWrapperPOC extends NavigationMixin(LightningElement) {
    navigateToObjectHome() {
        // Navigate to the Account home page
        this[NavigationMixin.Navigate]({
            type: 'standard__component',
            attributes: {
                componentName: 'vlocity_ins__vlocityLWCOmniWrapper'}
        });
    }

    recordPageUrl;

    connectedCallback() {
        // Generate a URL to a User record page
        // this[NavigationMixin.GenerateUrl]({
        //     type: 'standard__recordPage',
        //     attributes: {
        //         recordId: '0012g00000dOI9FAAW',
        //         actionName: 'view',
        //     },
        // }).then((url) => {
        //     this.recordPageUrl = url;
        // });
        this[NavigationMixin.Navigate]({
            type: 'standard__component',
            attributes: {
                componentName: 'vlocity_ins__vlocityLWCOmniWrapper'
            },
            state: {
                c__target: 'c:mHPPPRegistrationFormEnglish',
                c__layout: 'lightning', // or can be 'newport'
                c__tabIcon: 'custom:custom18',

            }
        })


    }
}