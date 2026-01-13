import {  LightningElement,  api   } from "lwc";
import pubsub from "vlocity_ins/pubsub";
import {  OmniscriptActionCommonUtil } from "vlocity_ins/omniscriptActionUtils";

export default class Mhp_mpViewDownloadIdCard extends LightningElement {
    showSpinner = false; 
    ParticipantsDetails = [];

    isMemberSelected;
    selectedMemberName;

    loggedInUserValue;
    loggedInUserMemberId;

    isDisplayErrorMessage = false;
    errorMessage = ''

    @api showRequestIdCard;


    // Getting Data from the Flex Cards Data Source
    @api
    get recordId() {
      return true;
    }

    // Set Data as required to the LWC.
    set recordId(value) {

      try {
        // showing the spinner.
        this.showSpinner = true;
        // Creating input to Integration Procedure
        let input = {
          userAccountId: value

        };
        // Creating new OmniscriptActionCommonUtil to call the IP
        let omniUtils = new OmniscriptActionCommonUtil();
        // Creating the required Parameters for calling an IP from the LWC
        const params = {
          input: JSON.stringify(input),
          sClassName: "vlocity_ins.IntegrationProcedureService",
          sMethodName: "mhpIP_mpSelectIDCard",
          options: "{}"
        };

        // Calling an IP
        omniUtils
          .executeAction(params, null, this, null, null)
          .then(response => {

            let tempResponse = JSON.parse(JSON.stringify(response));
            this.loggedInUserValue = JSON.parse(JSON.stringify(tempResponse.result.IPResult.loggedInUserValue));
            this.loggedInUserMemberId = JSON.parse(JSON.stringify(tempResponse.result.IPResult.loggedInUserMemberId));

            //Adding Select All to Checkbox element
            let selectAllData = {
              label: "Select All",
              memberNumber: "All",
              isSelected: false,
              imageFrontView: false,
              imageBackView: true
            }

            this.ParticipantsDetails = JSON.parse(JSON.stringify(tempResponse.result.IPResult.mergedList));
            this.ParticipantsDetails.forEach(element => {
              element.imageFrontView = element.cardFrontView == null || element.cardFrontView == undefined || element.cardFrontView == '' ? false : `data:image/png;base64,${element.cardFrontView}`;
              element.imageBackView = element.cardBackView == null || element.cardBackView == undefined || element.cardBackView == '' ? false : `data:image/png;base64,${element.cardBackView}`;
            });

            this.ParticipantsDetails.unshift(selectAllData);
            this.showSpinner = false;
          })
          .catch(error => {
            this.showSpinner = false;

          });

      


      } catch (error) {
        console.log('Something is Wrogn ---> ', error)
      }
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

      this.isDisplayErrorMessage = false;

      try {

        let selectedMembers = [];
        let loggedInUserSelected = false;
        let otherUserSelected = false;

        this.ParticipantsDetails.forEach(rec => {

          if (rec.memberNumber != 'All' && rec.isSelected && rec.memberNumber == this.loggedInUserMemberId) {
            loggedInUserSelected = true;
          }

          if (rec.memberNumber != 'All' && rec.isSelected && rec.memberNumber != this.loggedInUserMemberId) {
            otherUserSelected = true;
          }

          if (rec.memberNumber != 'All' && rec.isSelected) {
            selectedMembers.push(rec.memberNumber);
          }

        });

        if (selectedMembers.length != 0) {

          if (loggedInUserSelected && otherUserSelected) {

            this.isDisplayErrorMessage = true;
            this.errorMessage = 'Unfortunately, you cannot request ID card for multiple members at once. Please select the logged in member name to create the request from here.'

          } else if (!loggedInUserSelected && otherUserSelected) {

            this.isDisplayErrorMessage = true;
            this.errorMessage = 'Unfortunately, you cannot request ID card for the selected member from here. To create a request, please login as the member.'

          } else {

            pubsub.fire("displayRequestIdCard", "displayRequestIdCardEvent", {
              ContextId: this.loggedInUserValue
            });
          }
        }

      } catch {
        this.isDisplayErrorMessage = false;
      }
      // Firing a Pubsub to open an OS as a Modal Pop-up from Flex Card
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
              });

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
                  sMethodName: "mhpIP_mpDownloadIDCard",
                  options: "{}"
                };

                // Calling an IP to download PDF
                omniUtils
                  .executeAction(params, null, this, null, null)
                  .then(response => {

                    let tempResponse = JSON.parse(JSON.stringify(response));
                    if (tempResponse.result.IPResult != null) {
                      var files =  [];
                      tempResponse.result.IPResult.forEach((card) => {
                            files.push({
                              filename : card.memberNumber + ".pdf",
                              download : "data:application/octet-stream;base64," + card.cardView
                            });
                        });
                      this.download_files(files);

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
      this.isDisplayErrorMessage = false;
      this.isMemberSelected = eve.target.checked;
      this.selectedMemberName = eve.target.name;
    }

    download_files(files) {
      
      function download_next(i) {
        if (i >= files.length) {
          return;
        }
        var a = document.createElement('a');
        a.href = files[i].download;
        a.target = '_parent';
        // Use a.download if available, it prevents plugins from opening.
        if ('download' in a) {
          a.download = files[i].filename;
        }
        // Add a to the doc for click to work.
        (document.body || document.documentElement).appendChild(a);
        if (a.click) {
          a.click(); // The click method is supported by most browsers.
        } 
        // Delete the temporary link.
        a.parentNode.removeChild(a);
        // Download the next file with a small timeout. The timeout is necessary
        // for IE, which will otherwise only download the first file.
        setTimeout(function() {
          download_next(i + 1);
        }, 500);
      }
      // Initiate the first download.
      download_next(0);
  }

}