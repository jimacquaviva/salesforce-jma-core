import { LightningElement } from "lwc";
import { loadStyle } from 'lightning/platformResourceLoader';
import customStyles from "@salesforce/resourceUrl/utilityStyles";

export default class CustomStyleLoader extends LightningElement {
  connectedCallback() {
    Promise.all([loadStyle(this, customStyles)]);
  }
}