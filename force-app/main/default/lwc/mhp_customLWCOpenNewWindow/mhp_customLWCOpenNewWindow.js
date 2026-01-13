import {
    LightningElement,
    api
} from 'lwc';
import {
    NavigationMixin
} from 'lightning/navigation';
export default class mhp_customLWCOpenNewWindow extends NavigationMixin(LightningElement) {
    //variables for dynamic label, css and url
    @api buttonLable;
    @api url;
    @api css;
    // Navigation to web page 

    navigateToWebPage(eve) {
        eve.preventDefault();
        this[NavigationMixin.GenerateUrl]({
            type: 'standard__webPage',
            attributes: {
                url: this.url
            }
        }).then(generatedUrl => {
            window.open(generatedUrl, "windowName", "height=784,width=1366");
        });
    }
}