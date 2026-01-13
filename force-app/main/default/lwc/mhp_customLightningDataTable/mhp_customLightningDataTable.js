import {
    LightningElement,
    track,
    api
} from 'lwc';
import {
    NavigationMixin
} from "lightning/navigation";
import pubsub from 'vlocity_ins/pubsub';
import {
    OmniscriptBaseMixin
} from 'vlocity_ins/omniscriptBaseMixin';
export default class Mhp_customLightningDataTable extends OmniscriptBaseMixin(NavigationMixin(LightningElement)) {

    @api recordsAttributeVar;

    @track noData = false;
    @track tableData;
    @track columns;
    @track isLoaded = false;

    connectedCallback() {
        try {

            this.loadData();


        } catch (error) {
            console.log('Error 1111--->', error);
        }

    }

    loadData() {
        try {
            // setTimeout(() => {
            let tempRecords = JSON.parse(JSON.stringify(this.recordsAttributeVar));

            console.log('Data from Flex Card is ..', JSON.parse(JSON.stringify(tempRecords)));
            this.isLoaded = false;
            this.columns = tempRecords[0].fields;
            this.tableData = tempRecords[0].values;
            this.isLoaded = true;

            //   }, "1000")




            // if (!this.tempRecords.errorMSG) {
            //     this.noData = true
            // }
            // console.log('Fields are -- > ', JSON.parse(JSON.stringify(this.columns)));
            // console.log('Values  are -- > ', JSON.parse(JSON.stringify(this.tableData)));
        } catch (error) {
            console.log('Error 123--->', error);
        }

    }



    handleSortdata(event) {
        try {


            this.sortBy = event.detail.fieldName;
            this.sortDirection = event.detail.sortDirection;
            this.sortData(event.detail.fieldName, event.detail.sortDirection);
        } catch (error) {
            console.log('Error 456--->', error);
        }
    }

    sortData(fieldname, direction) {
        try {

            console.log('Field Name is ', fieldname);
            let parseData = JSON.parse(JSON.stringify(this.tableData));
            let keyValue = a => {
                return a[fieldname];
            };



            let isReverse = direction === "asc" ? 1 : -1;
            let column = this.columns.find(c => c.fieldName === fieldname);
            let parser = (v) => v;
            if (column.type === 'Date') {
                parser = (v) => (v && new Date(v));
            }
            parseData.sort((x, y) => {
                x = parser(keyValue(x)) ? parser(keyValue(x)) : ""; // handling null values
                y = parser(keyValue(y)) ? parser(keyValue(y)) : "";

                // sorting values based on direction
                return isReverse * ((x > y) - (y > x));
            });

            this.tableData = parseData;



            // let sortResult = [...this.tableData]; // Same as Object.assign([], this.data)
            // let parser = (v) => v;
            // let column = this.columns.find(c => c.fieldName === fieldname);
            // if (column.type === 'Date') {
            //     parser = (v) => (v && new Date(v));
            // }
            // let sortMult = direction === 'asc' ? 1 : -1;
            // this.tableData = sortResult.sort((a, b) => {
            //     let a1 = parser(a[fieldname]),
            //         b1 = parser(b[fieldname]);
            //     let r1 = a1 < b1,
            //         r2 = a1 === b1;
            //     return r2 ? 0 : r1 ? -sortMult : sortMult;
            // });
            // console.log('Sorting Records');


        } catch (error) {
            console.log('Error 789--->', error);
        }

    }

    handleClick(event) {
        try {

            if (event.detail.action.name === "navToRec") {
                // this.accountId = event.detail.row.TargetAccountId;
                this.navigateToAccountRecordView(event.detail.row.AccountId);
            }
            if (event.detail.action.name === "nextStep") {
                var interactionAvaliable = false;
                console.log('Interaction Id ', event.detail.row.interactionId)
                console.log('Condi-1 ', event.detail.row.interactionId != "{Parent.customerInteractionId}");
                console.log('Condi-2', event.detail.row.interactionId != "null");
                console.log('Condi-3', event.detail.row.interactionId);
                console.log('selected MemberID ------> ', event.detail.row.memberID);
                console.log('caller Identifed ------> ', event.detail.row.IsIdentified);
                console.log('event.detail.row.launchedFrom--', event.detail.row.launchedFrom);
                if ((event.detail.row.interactionId != "" && event.detail.row.interactionId != null && event.detail.row.interactionId != undefined && event.detail.row.interactionId != "null" && event.detail.row.interactionId != "{Parent.customerInteractionId}" && event.detail.row.interactionId != "{interactionID}")) {
                    console.log('Interaction Id Is --------', event.detail.row.interactionId)
                    console.log('event.detail.row.launchedFrom--', event.detail.row.launchedFrom);
                    interactionAvaliable = true;
                }
                if (event.detail.row.launchedFrom == 'Provider') {
                    this.omniApplyCallResp({
                        'selectedNPI': event.detail.row.NPI,
                        'ProviderName': event.detail.row.accountName,
                        'launchedFrom': 'Provider',
                        'interactionId': event.detail.row.interactionId,
                        'isInteractionAvailable': interactionAvaliable,
                        'isMemberSelected': false,
                        'isProviderSelected': true,
                        'isFacilitySelected': false,
                        'selectedAccountId': event.detail.row.AccountId
                    });
                }

                if (event.detail.row.launchedFrom == 'Member') {
                    console.log('Launched From ', event.detail.row.launchedFrom)
                    this.omniApplyCallResp({
                        'selectedMemberId': event.detail.row.memberID,
                        'launchedFrom': 'Member',
                        'interactionId': event.detail.row.interactionId,
                        'isInteractionAvailable': interactionAvaliable,
                        'isCallerIdentifiedFromLWC': event.detail.row.IsIdentified,
                        'isMemberSelected': true,
                        'isProviderSelected': false,
                        'isFacilitySelected': false,
                        'selectedAccountId': event.detail.row.AccountId
                    });

                }

                if (event.detail.row.launchedFrom == 'Facility') {
                    console.log('Launched From and ProviderId is ', event.detail.row.providerId)
                    this.omniApplyCallResp({
                        'selectedProviderId': event.detail.row.providerId,
                        'FacilityName': event.detail.row.accountName,
                        'launchedFrom': 'Facility',
                        'interactionId': event.detail.row.interactionId,
                        'isInteractionAvailable': interactionAvaliable,
                        'isMemberSelected': false,
                        'isProviderSelected': false,
                        'isFacilitySelected': true,
                        'selectedAccountId': event.detail.row.AccountId
                    });

                }

                this.omniNextStep();
            }
        } catch (error) {
            console.log('Error 789--->', error);
        }

    }

    navigateToAccountRecordView(accId) {
        //console.log('Object Name is ',this.object);
        //console.log("Calling acc record page " + this.accountId);
        this[NavigationMixin.Navigate]({
            type: "standard__recordPage",
            attributes: {
                recordId: accId,
                objectApiName: "Account",
                actionName: "view"
            }
        });
    }




}