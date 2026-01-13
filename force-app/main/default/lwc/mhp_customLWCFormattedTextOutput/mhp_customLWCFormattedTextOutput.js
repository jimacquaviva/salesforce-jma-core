import { LightningElement,api} from 'lwc';

export default class mhp_customLWCFormattedTextOutput extends LightningElement {
    
    //the attributes to be received from the flex card
    @api richText; //text to be shown
    @api customStyles; //custom css styles
    
}