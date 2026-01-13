/**********************************************************************
Author       :  Silverline
Class Name   :  MHP_UpdateCareRequestItem
Date Created :  19th, Sep 2022
Description  :  Class to update Procedure Code and Diagnosis Code fields on Care Request Item and Care Diagnosis by running on System Instance.
                This class is called from IP mhpIP_CreateCaseForCreateAuthFlowPP.
                Parameter passed = Array of Care Request Item and Care Diagnosis records and Case Id created.
**********************************************************************/
global without sharing class MHP_UpdateCareRequestItem implements vlocity_ins.VlocityOpenInterface {
  
    //Method that is used when calling apex class from Integration procedure
    public static Boolean invokeMethod(String methodName, Map < String, Object > input, Map < String, Object > outMap, Map < String, Object > options) {
      //checking the method name passed from IP
      if(methodName.equals('updateCRI')) {
            updateCRI(input, outMap, options);
      }
       return true;
    }
    
    //method that has the logic to populate the case record field for InterQual
    public static void updateCRI(Map<String,Object> inputMap, Map<String,Object> outMap, Map<String,Object> options){    
        
        //variable assignments by getting the data from the inputmap pass to the method
        Map<String, Object> tempMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(inputMap.get('Lists')));
        List<CareRequestItem> tempCRIList = (List<CareRequestItem>) JSON.deserialize(JSON.serialize(tempMap.get('CRIList')),List<CareRequestItem>.class);
        List<CareDiagnosis> tempCDList = (List<CareDiagnosis>) JSON.deserialize(JSON.serialize(tempMap.get('CDList')),List<CareDiagnosis>.class);
        Id caseId = (Id) JSON.deserialize(JSON.serialize(tempMap.get('CaseID')),Id.class);
        Id accId = (Id) JSON.deserialize(JSON.serialize(tempMap.get('accID')),Id.class);
        Id conId = (Id) JSON.deserialize(JSON.serialize(tempMap.get('conID')),Id.class);
        String profile = (String) JSON.deserialize(JSON.serialize(tempMap.get('profile')),String.class);
        Id careReqId = (Id) JSON.deserialize(JSON.serialize(tempMap.get('CareRequestId')),Id.class);
        String isProvider = (String) JSON.deserialize(JSON.serialize(tempMap.get('isSelectedProovider')),String.class); 
        String referringProviderId = (String) JSON.deserialize(JSON.serialize(tempMap.get('referringProviderId')),String.class);
        String servicingProviderId = (String) JSON.deserialize(JSON.serialize(tempMap.get('servicingProviderId')),String.class);
        
        //variable declarations 
        Set<String> diagnosisCodes = new Set<String>();
        Set<String> serviceCodes = new Set<String>();
        Map<Id,InterQualFieldsWrapper> caseWithInterQualWrapper = new Map<Id,InterQualFieldsWrapper>();
        List<Case> caseInterQualFieldsToUpdate = new List<Case>();
        
        //logics to form data to populate case record field for InterQual
        if(!tempCRIList.isEmpty()){
            for(CareRequestItem cri: tempCRIList){
                serviceCodes.add(cri.ProcedureCode__c);      
            } 
        }  

      
        System.debug('ServiceCodes are --> ' +serviceCodes);
        IQ_Codes__c[] IqCodes=[Select Id From IQ_Codes__c Where Is_IQ_Code__c = 'Y' AND Code__c IN:serviceCodes limit 1];

        System.debug('IQ Codes available are --> ' +IqCodes);
        

        

        if(!tempCDList.isEmpty()){
            for(CareDiagnosis cd: tempCDList){
                diagnosisCodes.add(cd.DiagnosisCode__c);      
            } 
        } 
        
        //Framing the map using the wrapper class 
        InterQualFieldsWrapper wrp = new InterQualFieldsWrapper();
        wrp.diagnosisCodes = diagnosisCodes;
        wrp.serviceCodes = serviceCodes;
        caseWithInterQualWrapper.put(caseId,wrp); 
        //Updating the Care Request Item
        if(isProvider == 'Provider'){
        CarERequest careReq = new CareRequest(Id=careReqId);
        //Get ContactId of Referring Provider 
        Account refAcc = [Select PersonContactId from Account where MHPProviderID__c =:referringProviderId limit 1];
        //Get ContactId of Referring Provider 
        Account SerAcc = [Select PersonContactId from Account where MHPProviderID__c =:servicingProviderId limit 1];
        // system.debug('The fetch Ids are , '+ refAcc.PersonContactId);
        careReq.RequestingPractitionerId = refAcc.PersonContactId;
        careReq.ServicingPractitionerId = SerAcc.PersonContactId;
        update careReq;

        }




        //Updating the case InterQual field
        Case csInterQual = new Case(Id=caseId); 
        
        if(profile == 'Administrative Provider Portal User')
        {
            csInterQual.AccountId = accId;
            csInterQual.ContactId = conId;
        }
        
        csInterQual.isProcedureCodeInIQList__c = IqCodes.size() > 0  ? true : false ; 
        csInterQual.iqmrs__InterQual_Codes_To_Evaluate__c = Json.serialize(caseWithInterQualWrapper.get(caseId));
        caseInterQualFieldsToUpdate.add(csInterQual);
        if(!caseInterQualFieldsToUpdate.isEmpty()){     
                update caseInterQualFieldsToUpdate;
        }
    } 
    
    //wrapper class used to form the structure to populate the case InterQual field
    public class InterQualFieldsWrapper{
      public Set<String> diagnosisCodes;
      public Set<String> serviceCodes;
    } 
}