import { LightningElement, api } from 'lwc';

export default class mhpStatusIndicator extends LightningElement {
  
    currentStep;
    objCaseInfo;
    progressSteps;

      @api
      get caseInfo() {
          return this._caseInfo;
      }
      set caseInfo(value) {
          this.objCaseInfo = JSON.parse(JSON.stringify(value));
      }

    connectedCallback() {
        let objCase = [...this.objCaseInfo];

        this.progressSteps = objCase[0].hasOwnProperty('AllSteps') ? objCase[0].AllSteps : [];
        this.currentStep = objCase[0].currentstep;
    }
}