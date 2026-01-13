import { LightningElement,api, track} from 'lwc';
import pubsub from 'vlocity_ins/pubsub';


export default class Mhp_bpPagination extends LightningElement {

    recordsCount;
    totalPages = 0;
    pageSize = 20;
    theme = 'slds';
    pageNumbers;
    //@track recordsPerPage = 5;

    @track pageNumber;

    @api records;

    connectedCallback() {
        this.getRecords(); 
    }

    // get the total number of records count
    getRecords() {

        let tempRecordcount = JSON.parse(JSON.stringify(this.records));
       this.recordsCount = tempRecordcount[0].RecordsCount;
       //this.recordsCount = this.recordsPerPage;
        this.pageNumber = tempRecordcount[0].PageNumber;
        this.totalPages = Math.ceil(this.recordsCount / this.pageSize);
        //this.totalPages = Math.ceil(this.recordsCount/this.recordsPerPage);
        this.isNext = (this.pageNumber == this.totalPages || this.totalPages == 0);
        this.isPrev = (this.pageNumber == 1 || this.totalPages < this.pageSize);
        //this.isPrev = (this.pageNumber == 1 || this. totalPages < this.recordsPerPage);

        this.getpageNumbers();
    }

    // Generate page numbers for pagination , underline the selected page.
    getpageNumbers() {

        const pages = this.generatePages(Number(this.pageNumber) + 1, Number(this.totalPages));

        this.pageNumbers = pages.map(p => {
            const page = {
                index: p,
                className: `${this.theme}-button ${this.theme}-p-horizontal_x-small ${
                    p === Number(this.pageNumber) ? 'vloc-ins-selected-page' : ''
                }`
            };
            return page;
        });
    }

    // Generate the page numbers
    generatePages(current, last) {

        const buffer = 2;
        const leftCounter = current - buffer;
        const rightCounter = current + buffer + 1;
        const pages = [];

        let pagesWithEllipses = [];
        let prevPage;

        for(let i = 1; i <= last; i++) {

            if(i === 1 || i === last || (i >= leftCounter && i < rightCounter)) {
                pages.push(i);
            }
        }
    
        pages.forEach(page => {

            if(prevPage) {
            
                if(page - prevPage === buffer) {

                    pagesWithEllipses.push(prevPage + 1);

                } else if(page - prevPage !== 1) {

                    pagesWithEllipses.push('...');
                }
            }
            
            pagesWithEllipses.push(page);
            prevPage = page;
        });

        if(pagesWithEllipses.length === 1) {
            return [];
        }

        return pagesWithEllipses;
    } 

   // onclick handler for pagination
    goToPage(event) {

        let tempIndex =  event.target.dataset.index;

        if(tempIndex == "next") {
        
            this.pageNumber = Number(this.pageNumber)+1;
        
        } else if(tempIndex == "prev") {
        
            this.pageNumber = Number(this.pageNumber)-1;
        
        } else {
        
            this.pageNumber = tempIndex;
        }
        
        this.isNext = (this.pageNumber == this.totalPages || this.totalPages == 0);
        this.isPrev = (this.pageNumber == 1 || this.totalPages < this.pageSize);
        
        this.getpageNumbers();

        if(event.target.dataset.index !== '...') {

            pubsub.fire("mhp_ppFindCareSearchResults","event", {"currentPage" : this.pageNumber });
        }
    }
}