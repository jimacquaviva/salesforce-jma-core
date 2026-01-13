import { LightningElement } from 'lwc';
import { loadStyle } from 'lightning/platformResourceLoader';
export default class Mhp_mp_member360CustomCss extends LightningElement {


    async connectedCallback() {

        try{
            let origin=window.location.origin
            let path=origin+'/resource/mhp_Member360_CustomCSS'
            await loadStyle(this,path);
        }catch(e){
            console.log('got an error ' , e);
        }

    }

}