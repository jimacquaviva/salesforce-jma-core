import { LightningElement, track } from "lwc";
import { OmniscriptBaseMixin } from "vlocity_ins/omniscriptBaseMixin";

export default class mhp_CustomNextButtonForMemberInquiries extends OmniscriptBaseMixin(LightningElement) {
	
	@track showSearchButton = false;
	
	connectedCallback(){
		var omniJsonData = JSON.parse(this.omniJsonDataStr);
				
				if(omniJsonData.StepNewInquiry.BlockInquiry != undefined && omniJsonData.StepNewInquiry.BlockInquiry.SelectTypeOfInquiry == 'Request Primary Care Provider (PCP) Change')
				{
					this.showSearchButton = true;

				}
		
	}	
	handleNext(event) {
		this.omniNextStep();
	}
}