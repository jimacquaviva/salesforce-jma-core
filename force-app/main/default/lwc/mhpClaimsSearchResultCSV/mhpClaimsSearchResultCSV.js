import { LightningElement } from 'lwc';
    import { OmniscriptBaseMixin } from 'vlocity_ins/omniscriptBaseMixin';
    export default class mhpClaimsSearchResultCSV extends OmniscriptBaseMixin(LightningElement) {
      
      connectedCallback() {
        
      }
      
    handleDownloadTemplate(){
        var headers = {
            Claim: "Claim",
            MemberName: "Member Name",
            DateofBirth: "Date of Birth",
            ServiceDate: "Service Date",
            TotalBilled: "Total Billed",
            PlanResponsibility: "Plan Responsibility",
            MemberResponsibility: "Member Responsibility",
            Status: "Status"
        };
        //Will use the below var to iterate from records(FlexCard). Need to get the confirmation about the datasource
        var values = {
            Claim: "0110151960497",
            MemberName: "John Smith",
            DateofBirth: "08/12/1965",
            ServiceDate: "10/7/2021",
            TotalBilled: "$1532.40",
            PlanResponsibility: "$1100.00",
            MemberResponsibility: "$1100.00",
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
        const fileTitle = "ClamisSearchResult";
        const exportedFilename = fileTitle ? fileTitle + ".csv" : "export.csv";
        if (navigator.msSaveBlob) {
            navigator.msSaveBlob(blob, exportedFilename);
        } 
        else if (navigator.userAgent.match(/iPhone|iPad|iPod/i)) {
            const link = window.document.createElement("a");
            link.href = "data:text/csv;charset=utf-8," + encodeURI(str);
            link.target = "_blank";
            link.download = exportedFilename;
            link.click();
        } 
        else {
            let downloadElement = document.createElement("A");
            downloadElement.href = "data:text/csv;charset=utf-8," + encodeURI(str);
            downloadElement.setAttribute("type", "hidden");
            downloadElement.target = "_blank";
            downloadElement.download = "Clamis Search Result.csv";
            document.body.appendChild(downloadElement);
            downloadElement.click();
        }
    }
}