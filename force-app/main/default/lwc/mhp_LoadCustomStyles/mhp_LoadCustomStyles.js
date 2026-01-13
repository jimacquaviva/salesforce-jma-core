import { LightningElement } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
export default class Mhp_LoadCustomStyles extends LightningElement {


    async connectedCallback() {

        try{
            let origin=window.location.origin
            let path=origin+'/resource/mhpStaticResource'
            await loadStyle(this,path);
        }catch(e){
            console.log('got an error ' , e);
        }

    }

}