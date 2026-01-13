import { api, track } from 'lwc';
//import { remoteActionBatchProcessor } from 'vlocity_ins/insUtility';
import { LABELS } from './modifiedInsCustomHandlertableLabels.js';
import { dataFormatter, navigateActionUtils, commonUtils } from 'vlocity_ins/insUtility';
import { debounce } from 'vlocity_ins/utility';
import DataTable from 'vlocity_ins/dataTable';
import modifiedInsCustomHandlertable from './modifiedInsCustomHandlertable.html';
import pubsub from 'vlocity_ins/pubsub';
//import DATEFORMAT from '@salesforce/i18n/dateTime.shortDateFormat';
import dayjs from 'vlocity_ins/dayjs';

// TODO: Add other possible filter types
const filterTypes = {
    select: 'picklist'
};
const actionTypes = {
    action: 'link',
    actionmenu: 'menu'
};

export default class ModifiedInsCustomHandlertable extends DataTable {
    @api recordId;
    @api recordsattributevar; //attribute passed from flexcard
    @api theme = 'slds';
    @api remoteClass;
    @api remoteMethod;
    @api inputMap;
    @api displaySettings;
    @api pagesize = 10;

    @track filters = [];
    @track customFilters = [];

    labels = LABELS;
    localizedDateFormat = "MM/DD/YYYY"; //DATEFORMAT.toUpperCase();
    searchPlaceholder;
    searchFilterCount = 0;
    formChannel = `modifiedInsCustomHandlertable-${dataFormatter.uniqueKey()}`;
    pubsubPayload = {
        changeFieldValue: this.handleFilterChange.bind(this)
    };
    rawColumns = [];

    render() {
        return modifiedInsCustomHandlertable;
    }

    connectedCallback() {
        this.displaySettings = this.convertToJSON(this.displaySettings);
      /*  this.inputMap = this.convertToJSON(this.inputMap);
        if (this.recordId) {
            Object.keys(this.inputMap).forEach(key => {
                if (this.inputMap[key] === 'recordIdValue') {
                    this.inputMap[key] = this.recordId;
                }
            });
        } */
        this.loadData();
        pubsub.register(this.formChannel, this.pubsubPayload);
    }

    loadData() {
        
        let tempRecords =  JSON.parse(JSON.stringify(this.recordsattributevar));
        this.isLoaded = false;
      /*  if (!this.remoteClass || !this.remoteMethod) {
            let missingParameter = '';
            if (!this.remoteClass) {
                missingParameter = 'remoteClass';
            } else if (!this.remoteMethod) {
                missingParameter = 'remoteMethod';
            }
            const errorMessage = LABELS.InsMissingRequiredParameterError.replace('{0}', missingParameter);
            this.isLoaded = true;
            commonUtils.showErrorToast.call(this, errorMessage);
            return Promise.reject(errorMessage);
        }

        return remoteActionBatchProcessor
            .create(this.remoteClass, this.remoteMethod, this.inputMap, {
                batchInfoMethod: this.inputMap.batchInfoMethod,
                afterBatchRequest: this.afterBatchRequest
            })
            .execute()
            .then(resp => {
                if (resp.errors && resp.errors.length) {
                    return Promise.reject({ message: resp.errors.join() });
                }
                //Process results in OBDRresp, result or data property.
                const data = resp.data || resp.OBDRresp || resp.IPResult;
                this.rawColumns = data.fields;
                this.initializeColumns(this.rawColumns);
                this.issortavailable = this.columns.some(col => col.sortable);
                this.records = data.values;
                this.applyDefaultSort();
                this.initializeSearchFilters();
                this.formatCells();
                return Promise.resolve(resp);
            })
            .catch(respError => {
                this.records = [];
                this.handleErrors(respError);
            })
            .finally(() => {
                this.isLoaded = true;
            }); */
                this.rawColumns = tempRecords[0].fields; //assigning the fields node from tempRecords 
                this.initializeColumns(this.rawColumns); 
                this.issortavailable = this.columns.some(col => col.sortable);
                this.records = tempRecords[0].values != "NullString"?tempRecords[0].values:[]; //assigning the values node after a null check from tempRecords
                this.applyDefaultSort();
                this.initializeSearchFilters();
                this.formatCells();  
                this.isLoaded = true;
    }

    convertToJSON(jsonString = {}) {
        try {
            if (typeof jsonString === 'string') {
                jsonString = JSON.parse(jsonString);
            }
        } catch (e) {
            console.error(e);
        }
        return jsonString;
    }

    handleErrors(resp) {
        commonUtils.showErrorToast.call(this, resp);
        this.isLoaded = true;
    }

    /**
     * Applies default sort for field values, if any.
     */
    applyDefaultSort() {
        const defaultSort = this.columns.find(col => col.defaultSort);
        if (defaultSort && this.records) {
            const fieldName = defaultSort.fieldName;
            const direction = defaultSort.sortType;
            const reverse = direction === 'desc' ? -1 : 1;
            this.records.sort((objA, objB) => {
                const fieldValueA = objA[fieldName];
                const fieldValueB = objB[fieldName];
                if (fieldValueA === fieldValueB) {
                    return 0;
                }
                return reverse * ((fieldValueA > fieldValueB ? 1 : -1) - (fieldValueB > fieldValueA ? 1 : -1));
            });
        }
    }

    /**
     * Sets the columns for data table component
     * @param {Array} columns
     */
    initializeColumns(columns) {
        this.columns = columns.map(col => {
            if (col.dataType === 'date') {
                col.format = this.localizedDateFormat;
            }
            const { name: fieldName, dataType: type, ...rest } = { ...col };
            return {
                fieldName,
                type,
                ...rest
            };
        });
    }

    /**
     * Sets the filters available for the list and construct required format for filter component
     */
    initializeSearchFilters() {
        this.issearchavailable = this.columns.some(col => col.searchable);
        if (this.issearchavailable) {
            const searchColumns = this.columns.filter(col => col.searchable).map(header => header.label);
            this.searchPlaceholder = this.labels.InsDynamicSearchBy.replace('{0}', searchColumns.join(', '));
            this.searchFilterCount += 1;
        }
        this.filters = this.columns.filter(col => col.filterSettings);
        this.filters.forEach(filter => {
            filter.filterSettings.value = '';
            filter.filterSettings.isUpdateable = true;
            filter.filterSettings.fieldName = filter.fieldName;
            filter.filterSettings.label = filter.label;
            filter.filterSettings.dataType = filterTypes[filter.filterSettings.type] || filter.filterSettings.type;
            if (filter.filterSettings.dataType === 'date') {
                filter.filterSettings.format = this.localizedDateFormat;
            }
            this.searchFilterCount++;
        });
    }

    formatCells() {
        this.records = this.records.map(rec => {
            Object.keys(rec).forEach(key => {
                let val = rec[key];
                const columnDefinition = this.rawColumns.find(col => col.name === key);
                if (columnDefinition && columnDefinition.dataType && actionTypes[columnDefinition.dataType]) {
                    const actions = columnDefinition.actions.map((el, index) => {
                        return navigateActionUtils.formatActionData(el, val[index]);
                    });

                    let columnDisplaySettings = (this.displaySettings.column && this.displaySettings.column[key]) || {};
                    const actionMetadata = {
                        type: actionTypes[columnDefinition.dataType],
                        actions,
                        ...columnDisplaySettings
                    };
                    val = actionMetadata;
                }
                // Apply field display setting depending on value value
                if (
                    this.displaySettings.fieldValues &&
                    this.displaySettings.fieldValues[key] &&
                    this.displaySettings.fieldValues[key][val]
                ) {
                    val = {
                        value: val,
                        ...this.displaySettings.fieldValues[key][val]
                    };
                }
                rec[key] = val;
            });
            return rec;
        });
    }

    /**
     * Handles change event for filter
     * @param {Object} payload Pubsub payload
     */
    handleFilterChange(payload) {
        let updatedFilter = this.filters.find(filter => filter.fieldName === payload.fieldName);
        let updatedCustomFilter = this.customFilters.find(filter => filter.fieldName === payload.fieldName);
        if (updatedFilter) {
            updatedFilter.filterSettings.value = payload.value || '';
            this.applySearchFilters();
        } else if (updatedCustomFilter) {
            updatedCustomFilter.filterSettings.value = payload.value || '';
            updatedCustomFilter.filterSettings.changeHandler(updatedCustomFilter.filterSettings.value);
        }
    }

    /**
     * Applies the search value and filter values to list
     */
    applySearchFilters() {
        this.isLoaded = false;
        this.currentPage = 0;
        this.filteredData = (this.records || []).filter(record => {
            // Perform search on records
            const hasSearchResult = this.searchInput
                ? this.searchFields.some(searchField => {
                      if (record[searchField]) {
                          return this.performSearch(record[searchField]);
                      }
                      return false;
                  })
                : true;
            // Apply filters
            const filterWithValues = this.filters.filter(field => field.filterSettings.value !== '');
            const hasFilterResult = filterWithValues.length
                ? filterWithValues.every(filter => {
                      const filterSettings = filter.filterSettings;
                      if (filter.type === 'date') {
                          const dateFieldValue = dayjs(record[filter.fieldName]).format(this.localizedDateFormat);
                          const dateFilterValue = dayjs(filterSettings.value).format(this.localizedDateFormat);
                          return dateFieldValue === dateFilterValue;
                      }
                      return filterSettings.value === record[filter.fieldName];
                  })
                : true;
            return hasSearchResult && hasFilterResult;
        });
        this.itemCount = this.filteredData.length;
        if (this.itemCount === 0) {
            this.tablePageData = [];
            this.totalNumberOfPages = 0;
            this.isLoaded = true;
        } else {
            this.isLoaded = false;
        }
        this.handleRecords(null, true);
    }

    /**
     * Perform string search on different types of cell
     * @param {*} cellValue
     * @returns {Boolean} Result if string is found
     */
    performSearch(cellValue) {
        if (cellValue.actions && cellValue.actions.length) {
            return cellValue.actions[0].label && this.isStringFound(this.searchInput, cellValue.actions[0].label);
        }
        return this.isStringFound(this.searchInput, cellValue.value || cellValue);
    }

    /**
     * Do a case-insensitive string search for 'searchString' in 'sourceString'
     * @param {String} searchString
     * @param {String} sourceString String where to search for 'searchString'
     * @returns {Boolean}
     */
    isStringFound(searchString, sourceString) {
        return sourceString
            .toString()
            .toLowerCase()
            .includes(searchString.toLowerCase());
    }

    /**
     * Handles onchange event of search input field
     */
    searchKeyChangeHandler = debounce(target => {
        this.isSearchFocused = true;
        this.searchInput = target.value;
        this.applySearchFilters();
    }, 500);

    get hasSearchOrFilters() {
        return this.searchFilterCount >= 1;
    }

    get hasResetSearch() {
        return this.searchFilterCount >= 2;
    }

    /**
     * Handles onclick of reset search button
     */
    resetSearch() {
        this.resetSearchAndFilterValues();
        this.applySearchFilters();
    }

    resetSearchAndFilterValues() {
        this.searchInput = '';
        this.template.querySelector('.vloc-ins-search').value = '';
        this.filters.forEach(filter => {
            filter.filterSettings.value = '';
        });
        this.filters = JSON.parse(JSON.stringify(this.filters));
    }

    get tableHeaderClass() {
        return `vloc-ins-table-head-cell ${this.theme}-p-horizontal_x-small ${
            this.sortable ? `${this.theme}-is-sortable` : ''
        }`;
    }

    get tableClass() {
        return `${this.theme}-table ${this.theme}-table_header-fixed ${this.theme}-table_bordered vloc-ins-table`;
    }

    /**
     * Handles onclick of pagination
     * @param {Object} event
     * @param {Number} pageNum
     */
    goToPage(event, pageNum) {
        if (event.target.dataset.index !== '...') {
            super.goToPage(event, pageNum);
        }
    }

    get pageNumbers() {
        const pages = this.generatePages(this.currentPage + 1, this.totalNumberOfPages);
        return pages.map(p => {
            const page = {
                index: p,
                className: `${this.theme}-button ${this.theme}-p-horizontal_x-small ${
                    p === this.currentPage + 1 ? 'vloc-ins-selected-page' : ''
                }`
            };
            return page;
        });
    }

    /**
     * Generate page numbers for pagination
     * @param {Number} current Current page
     * @param {Number} last  Last page
     * @returns {Array} Array of page numbers
     */
    generatePages(current, last) {
        const buffer = 2;
        const leftCounter = current - buffer;
        const rightCounter = current + buffer + 1;
        const pages = [];
        let pagesWithEllipses = [];
        let prevPage;

        for (let i = 1; i <= last; i++) {
            if (i === 1 || i === last || (i >= leftCounter && i < rightCounter)) {
                pages.push(i);
            }
        }
        pages.forEach(page => {
            if (prevPage) {
                if (page - prevPage === buffer) {
                    pagesWithEllipses.push(prevPage + 1);
                } else if (page - prevPage !== 1) {
                    pagesWithEllipses.push('...');
                }
            }
            pagesWithEllipses.push(page);
            prevPage = page;
        });
        if (pagesWithEllipses.length === 1) {
            return [];
        }
        return pagesWithEllipses;
    }

    /**
     * Override sortRows from dataTable.js to return correct value for actionType fields sorting
     */
    sortRows = row => {
        let col = row.find(_item => _item.fieldName === this.sortingObj.sortField);

        let colValue = col.data.value;
        if (colValue && Object.values(actionTypes).includes(colValue.type)) {
            return colValue.actions[0].label;
        } else if (colValue && colValue.formatting) {
            return colValue.value;
        }
        return colValue;
    };
}