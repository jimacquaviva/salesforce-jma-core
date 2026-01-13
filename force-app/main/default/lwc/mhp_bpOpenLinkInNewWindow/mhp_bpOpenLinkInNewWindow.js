import { LightningElement,api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
export default class Mhp_bpOpenLinkInNewWindow extends NavigationMixin(LightningElement) {
    //variables for dynamic label and url
    @api buttonLable;
    @api value;
    navigateToWebPage(){

        window.open(this.value, '_blank', 'location=yes,height=784,width=1000,scrollbars=yes,status=yes');
     }
}