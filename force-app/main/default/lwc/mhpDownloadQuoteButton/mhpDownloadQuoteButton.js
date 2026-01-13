import { LightningElement } from 'lwc';
import { NavigationMixin } from "lightning/navigation";
import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';

export default class MhpDownloadQuoteButton extends OmniscriptBaseMixin(NavigationMixin(LightningElement)) {

    contentDocID;
    downloadURL;

    connectedCallback(){
        this.generateDocumentURL();
    }
    
    generateDocumentURL(){
        var omniJsonData = JSON.parse(this.omniJsonDataStr);
        this.contentDocID = omniJsonData.hasOwnProperty('pdfGenContentVersionId') ? omniJsonData.pdfGenContentVersionId : '';
        
        let locationHref = window.location.href;
        let baseUrls = locationHref.split('/s/');

        this.downloadURL = baseUrls[0] + '/sfc/servlet.shepherd/version/download/' + this.contentDocID;
    }

    downloadFile(){
        this.generateDocumentURL();
        this[NavigationMixin.Navigate]({
                type: 'standard__webPage',
                attributes: {
                    url: this.downloadURL
                }
            }, false 
        );
    }
}