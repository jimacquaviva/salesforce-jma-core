import { LightningElement } from 'lwc';
    import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';
    export default class claimsSearchResultDownloadCSV extends OmniscriptBaseMixin(LightningElement) {
      
      connectedCallback() {
        // Call omniUpdateDataJson to update the omniscript
        // this.omniUpdateDataJson({'key':'value'});
      }
    handleDownloadTemplate(){
    var headers = {
        Claim: "Claim #",
        MemberName: "Member Name",
        DateofBirth: "Date of Birth",
        ServiceDate: "Service Date",
        TotalBilled: "Total Billed",
        PlanResponsibility: "Plan Responsibility",
        MemberResponsibility: "Member Responsibility",
        Status: "Status"
        };
    var values = {
        Claim: "0110151960497",
        MemberName: "John Smith",
        DateofBirth: "08/12/1965",
        ServiceDate: "10/7/2021",
        TotalBilled: "$1,532.40",
        PlanResponsibility: "$1,100.00",
        MemberResponsibility: "$1,100.00",
        Status: "Active"
        };
        const columnDelimiter = ",";
        const lineDelimiter = "\r\n";
        // const actualHeaderKey = Object.keys(headers);
        const headerToShow = Object.values(headers);
        const valuesToShow = Object.values(values);
        let str = "";
        str += headerToShow.join(columnDelimiter);
        str += lineDelimiter;
        str += valuesToShow.join(columnDelimiter);
        str += lineDelimiter;
        const blob = new Blob([str]);
        const fileTitle = "MassMoveCarrierIdFileUploadtemplate";
        const exportedFilename = fileTitle ? fileTitle + ".csv" : "export.csv";
        if (navigator.msSaveBlob) {
        navigator.msSaveBlob(blob, exportedFilename);
        } else if (navigator.userAgent.match(/iPhone|iPad|iPod/i)) {
        const link = window.document.createElement("a");
        link.href = "data:text/csv;charset=utf-8," + encodeURI(str);
        link.target = "_blank";
        link.download = exportedFilename;
        link.click();
        } else {
        let downloadElement = document.createElement("A");
        console.log("downloadElement", downloadElement);
        downloadElement.href = "data:text/csv;charset=utf-8," + encodeURI(str);
        downloadElement.setAttribute("type", "hidden");
        downloadElement.target = "_blank";
        downloadElement.download = "Mass Move File Upload Template.csv";
        document.body.appendChild(downloadElement);
        downloadElement.click();
        }
}
    }