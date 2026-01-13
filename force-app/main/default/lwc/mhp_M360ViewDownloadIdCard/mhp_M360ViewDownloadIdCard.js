import {
  LightningElement,
  api
} from "lwc";
import pubsub from "vlocity_ins/pubsub";
import {
  OmniscriptActionCommonUtil
} from "vlocity_ins/omniscriptActionUtils";


export default class Mhp_M360ViewDownloadIdCard extends LightningElement {

  showSpinner = false;
  ParticipantsDetails = [];


  isMemberSelected;
  selectedMemberName;

  loggedInUserValue;


  // Getting Data from the Flex Cards Data Source
  @api
  get recordId() {
    return true;
  }
  // Set Data as required to the LWC.
  set recordId(value) {
    try {
      this.loggedInUserValue = JSON.parse(JSON.stringify(value.loggedInUserValue));

      //Adding Select All to Checkbox element
      let selectAllData = {
        label: "Select All",
        memberNumber: "All",
        isSelected: false,
        imageFrontView: false,
        imageBackView: true
      }
      this.ParticipantsDetails = JSON.parse(JSON.stringify(value.mergedList));
      this.ParticipantsDetails.forEach(element => {
        element.imageFrontView = element.cardFrontView == null || element.cardFrontView == undefined || element.cardFrontView == '' ? false : `data:image/png;base64,${element.cardFrontView}`;
        element.imageBackView = element.cardBackView == null || element.cardBackView == undefined || element.cardBackView == '' ? false : `data:image/png;base64,${element.cardBackView}`;
      });
      this.ParticipantsDetails.unshift(selectAllData)
    } catch (error) {}

  }

  // When ever User selects the Member, this method executes to select Select All Logic and when one of the Mmeber is deselcted the Select All is removed. 
  get membersData() {
    try {
      let count = 0;
      if (this.selectedMemberName == 'All') {
        this.ParticipantsDetails.forEach(record => {
          record.isSelected = this.isMemberSelected
        })
        return this.ParticipantsDetails
      } else {
        this.ParticipantsDetails[0].isSelected = false;
        this.ParticipantsDetails.forEach(record => {
          if (this.selectedMemberName == record.memberNumber) {
            record.isSelected = this.isMemberSelected
          }
          if (record.isSelected) {
            count++;
          }
          if (this.ParticipantsDetails.length == count + 1) {
            this.ParticipantsDetails[0].isSelected = true;
          } else {
            this.ParticipantsDetails[0].isSelected = false;
          }

        })
        return this.ParticipantsDetails
      }
    } catch (error) {}

  }

  //Executing on click of Request Id Card
  onRequestIdCard() {
    // Firing a Pubsub to open an OS as a Modal Pop-up from Flex Card
    pubsub.fire("displayRequestIdCard", "displayRequestIdCardEvent", {
      ContextId: this.loggedInUserValue
    });
  }

  // Excute on click of Download ID Card Button.
  onDownloadIdCard() {
    try {
      this.showSpinner = true;
      let selectedMembers = [];
      // Assigning Selected Members to an Array to pass it to IP to fetch PDF data.
      this.ParticipantsDetails.forEach(rec => {
        if (rec.memberNumber != 'All' && rec.isSelected && rec.successFlag) {
          selectedMembers.push(rec.memberNumber);
        }
      })
      // Executing only when user selects atleast one member Id.
      if (selectedMembers.length != 0) {
        //Creating an Input to be sent to IP
        let input = {
          memberNumbers: selectedMembers,
          format: "pdf"
        };
        // Creating new OmniscriptActionCommonUtil to call the IP
        let omniUtils = new OmniscriptActionCommonUtil();
        // Creating the required Parameters for calling an IP from the LWC
        const params = {
          input: JSON.stringify(input),
          sClassName: "vlocity_ins.IntegrationProcedureService",
          sMethodName: "mhpIP_M360DownloadIDCard",
          options: "{}"
        };

        // Calling an IP to download PDF
        omniUtils
          .executeAction(params, null, this, null, null)
          .then(response => {

            let tempResponse = JSON.parse(JSON.stringify(response));
            if (tempResponse.result.IPResult != null) {
              tempResponse.result.IPResult.forEach((card) => {
                var a = document.createElement("a"); //Create <a>
                a.href = "data:application/pdf;base64," + card.cardView; //Image Base64 Goes here
                a.download = card.memberNumber + ".pdf"; //File name Here
                a.click();
              });
            }
            this.showSpinner = false;
            //   }
          })
          .catch(error => {
            this.showSpinner = false;
          });
      } else {
        this.showSpinner = false;
      }

    } catch (error) {
      this.showSpinner = false;
    }
  }

  // Method executes on selected a Checkbox.
  changeMethod(eve) {
    this.isMemberSelected = eve.target.checked;
    this.selectedMemberName = eve.target.name;
  }




}