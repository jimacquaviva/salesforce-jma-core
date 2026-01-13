import {OmniscriptBaseMixin} from 'vlocity_ins/omniscriptBaseMixin';
import OmniscriptStep from 'vlocity_ins/omniscriptStep';
import tmpl from './mhpLWCStepOverridePP.html';

export default class MhpLWCStepOverridePP extends OmniscriptBaseMixin(OmniscriptStep) {
    //to get rid of Setp name underline
    render(){
        return tmpl;
    }
}