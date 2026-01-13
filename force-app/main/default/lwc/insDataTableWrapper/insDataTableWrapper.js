import { LightningElement, api } from "lwc";
import template from "./insDataTableWrapper.html";

export default class InsDataTableWrapper extends LightningElement {
  _remoteClass;
  _remoteMethod;
  _inputMap;
  _pagesize = 10;
  // _recordId;

  render() {
    return template;
  }

  renderedCallback() {
    // super.renderedCallback();
    console.log('here');
  }

  connectedCallback() {
      console.log('here connectedCallback');
  }

  @api
  get ipRemoteClass() {
    return this._remoteClass;
  }

  set ipRemoteClass(remoteClass) {
    if (remoteClass) {
      this._remoteClass = remoteClass;
    }
  }

  @api
  get ipRemoteMethod() {
    return this._remoteMethod;
  }

  set ipRemoteMethod(remoteMethod) {
    if (remoteMethod) {
      this._remoteMethod = remoteMethod;
    }
  }

  @api
  get recordId() {
    return this._recordId;
  }

  set recordId(recordId) {
    console.log(this.recordId + "inside")
    if (recordId) {
      this._recordId = recordId;
      console.log(this._recordId + "inside set")
    }
  }

  @api 
  get records() {
    return this._records;
  }
  set records(value) {
    if (value) {
        this._records = value;
        
    }
  }

  @api 
  get ipInputMap() {
    return this._inputMap;
  }
  set ipInputMap(value) {
    if (value) {
        this._inputMap = value;
        
    }
  }
  
  @api
  get pagesize() {
    return this._pagesize;
  }

  set pagesize(pagesize) {
    if(pagesize) {
        this._pagesize = pagesize;
    }
  }

  get hasTableConfig() {
    return this._remoteMethod && this._remoteClass && this._inputMap;
  }
}