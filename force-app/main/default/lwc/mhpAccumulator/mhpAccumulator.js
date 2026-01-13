import { LightningElement, api } from 'lwc';

export default class MhpAccumulator extends LightningElement {
    @api valueColor = "";
    @api backgroundColor = "";
    @api value = 50;

    renderedCallback() {
        const container = this.template.querySelector('.accumulator');
        if (this.valueColor) container.style.setProperty("--value-color", this.valueColor);
        if (this.backgroundColor) container.style.setProperty("--background-color", this.backgroundColor);
        if (this.value) container.style.setProperty("--progress-bar-width", `${this.value}%`)
    }
}