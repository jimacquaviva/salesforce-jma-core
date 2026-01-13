/******************************************************************
Author       :  Silverline
Class Name   :  mhp_UpsertCase
Date Created :  25th, Nov 2022
Description  :  Class to Update case accountId and ContactId
**********************************************************************/

global with sharing class mhp_UpsertCase implements vlocity_ins.VlocityOpenInterface {

    public static Boolean invokeMethod(String methodName, Map < String, Object > input, Map < String, Object > outMap, Map < String, Object > options) {
    
        //checking the method name passed from IP
        if(methodName.equals('updateCase')) {
            updateCase(input, outMap, options);
        }
        return true;
    }
    
    public static void updateCase(Map<String,Object> inputMap, Map<String,Object> outMap, Map<String,Object> options) {
    
        Map<String, Object> tempMap = (Map<String, Object>) JSON.deserializeUntyped(JSON.serialize(inputMap.get('Lists')));
    
        Id caseId = (Id) JSON.deserialize(JSON.serialize(tempMap.get('CaseID')),Id.class);
        Id accountId = (Id) JSON.deserialize(JSON.serialize(tempMap.get('AccountId')),Id.class);
        Id contactId = (Id) JSON.deserialize(JSON.serialize(tempMap.get('ContactId')),Id.class);
        
        update new Case(Id=caseId, AccountId = accountId, ContactId = contactId);
    }
}