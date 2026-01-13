/***************************************
@ Class Name: SL_InsurancePolicyParticipant
@ Description: Trigger on InsurancePolicyParticipant object to create account share records.
@ Created By: Silverline
@ Created Date: 3rd January 2023
*****************************************/

trigger SL_InsurancePolicyParticipant on InsurancePolicyParticipant (after insert, after update) {

     SL_InsurancePolicyParticipantTrgrHandler.addShareRecorrds(Trigger.New,Trigger.oldMap);     
}