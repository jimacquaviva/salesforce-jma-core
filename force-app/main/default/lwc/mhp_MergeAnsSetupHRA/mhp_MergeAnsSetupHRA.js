import { LightningElement } from 'lwc';
import {OmniscriptBaseMixin} from "vlocity_ins/omniscriptBaseMixin";
export default class Mhp_MergeAnsSetupHRA extends OmniscriptBaseMixin(LightningElement) {


    connectedCallback() {
        var omniJsonData = JSON.parse(this.omniJsonDataStr);
        var assementAnsSelect = omniJsonData.AssessmentAnsSelect;
        var oldSelectAnswerList = omniJsonData.OldAnswerList;
        var selectNewQueList = omniJsonData.SelectQueList;
        var FreeTextNewQueList = omniJsonData.FreeTextQueList;
        var lstAnswersForMedication = [];
        var lstMedicationsSelectedInUI = omniJsonData.NewMedicationNameAns;

        //Iterate over oldAnswerList..
        oldSelectAnswerList.forEach(objOldMultiSingleAns => {
            
           //Get the newly created question id by matching the question name from the old answer from new question list
            var objNewQuestion = selectNewQueList.find(obj => obj.vlocity_ins__Question__c == objOldMultiSingleAns.QuestionName);
            if(objNewQuestion){
                objOldMultiSingleAns.QuestionId = objNewQuestion.Id;
            }
        
            //Get the answer selected in the UI by matching the question from new question list.
            var objAnsSelectedInUI = assementAnsSelect.find(obj => obj.question == objOldMultiSingleAns.QuestionName);
            if(objAnsSelectedInUI) {
		
                //If selected answer is multi select, then it will contains ';', split it and match it with the fetched answer 
                //For single answers directly match the answer.
                if((objAnsSelectedInUI.answer.includes(';') && objAnsSelectedInUI.answer.split(';').includes(objOldMultiSingleAns.OldAnswer)) || objAnsSelectedInUI.answer == objOldMultiSingleAns.OldAnswer) {		               
                    objOldMultiSingleAns.Selected = true;		
                } 
            }
        }); 

        

       //Check if there are multiple answers.

    if(lstMedicationsSelectedInUI != null){
       
       if(lstMedicationsSelectedInUI.length > 1) {
        let i=1;
            lstMedicationsSelectedInUI.forEach((objMedicationsSelectedInUI)=> {
                
                //Get the newly created question id by matching the name
                var objNewQuestion = FreeTextNewQueList.find(obj => obj.vlocity_ins__Question__c == objMedicationsSelectedInUI.question);
                
                    if(objNewQuestion) {				
                        
                        lstAnswersForMedication.push({
                            QuestionId : objNewQuestion.Id,
                            QuestionType : objNewQuestion.vlocity_ins__QuestionType__c,
                            Answer : objMedicationsSelectedInUI.answer,
                            Name : (i*10)
                        });
                    }
                i++;
            })
       } else if(lstMedicationsSelectedInUI.length == 1){
                var objMedicationsSelectedInUI = lstMedicationsSelectedInUI[0];
                var objNewQuestion = FreeTextNewQueList.find(obj => obj.vlocity_ins__Question__c == objMedicationsSelectedInUI.question);
                
                if(objNewQuestion) {			
                        
                    lstAnswersForMedication.push({
                        QuestionId : objNewQuestion.Id,
                        QuestionType : objNewQuestion.vlocity_ins__QuestionType__c,
                        Answer : objMedicationsSelectedInUI.answer,
                        Name : 10
                    });
                }
       } 
    }
       
       //Sending updated old answer list back to omniscript
	    
	    this.omniApplyCallResp({"NewMedicationNameAns" : lstAnswersForMedication, "OldAnswerList" : oldSelectAnswerList});
	    this.omniNextStep();
          
    }
}