/**********************************************************************
Author       :  Silverline
Class Name   :  MHP_AccountHRAHelper
Date Created :  6th, Sep 2022
Description  :  Class to update DateofHRACompletion__c field on account bypassing sharing rules
                This class is called from IP mhpIP_PostUserAnswers.
                Parameter passed = userAccountId
**********************************************************************/
global without sharing class MHP_AccountHRAHelper implements vlocity_ins.VlocityOpenInterface {
  
    //Method that is used when calling apex class from Integration procedure
    public static Boolean invokeMethod(String methodName, Map < String, Object > input, Map < String, Object > outMap, Map < String, Object > options) {
      
      if(methodName.equals('updateAccountForHRA')) {
            updateAccountForHRA(input, outMap, options);
       }
       
       return true;
    }
    
    public static void updateAccountForHRA(Map<String,Object> inputMap, Map<String,Object> outMap, Map<String,Object> options){    
        String userAccountId = (String)inputMap.get('userAccountId');
        List<Account> accList = new List<Account>([SELECT Id, DateofHRACompletion__c FROM Account WHERE Id =:userAccountId]); 
        if(!accList.isEmpty()){
            for(Account acc : accList){
                acc.DateofHRACompletion__c = Date.today();
            }   
            update accList;
        }  
    }
}