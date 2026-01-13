import { LightningElement } from 'lwc';
    export default class pocMemberSearchHP extends LightningElement {

        value = 'Memeber ID';

        get options() {
            return [
                { label: 'Memeber ID', value: 'Memeber ID' },
                { label: 'Memeber Name', value: 'Memeber Name' },
            ];
        }

        handleChange(event) {
            this.value = event.detail.value;
        }
    }