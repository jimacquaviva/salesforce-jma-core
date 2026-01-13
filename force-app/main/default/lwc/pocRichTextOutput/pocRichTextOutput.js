import { LightningElement,api } from 'lwc';
    import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';
    export default class pocRichTextOutput extends OmniscriptBaseMixin(LightningElement) {
      @api richtext;

      connectedCallback() {
        //var dataTemp = JSON.parse(JSON.stringify(this.records[0]));
        //this.richtext1 = dataTemp.CaseComment;
        //  this.richtext = "Hi Kelly,\r\n\r\nI am part of the Member Services team at MetroPlusHealth. I am responding about a question you had sent in earlier this week. We would like to set up a call with you to discuss the member’s questions that was asked. Please let me know a few good times that would work for you. \r\n\r\nBest,\r\nRoger\r\n\r\nRoger Franklin\r\nMember Service Associate";
        // Call omniUpdateDataJson to update the omniscript
        // this.omniUpdateDataJson({'key':'value'});
      }
    
    }