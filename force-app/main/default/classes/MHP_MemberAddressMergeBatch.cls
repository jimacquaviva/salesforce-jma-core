/**********************************************************************
Author       :  Silverline
Class Name   :  MHP_MemberAddressMergeBatch
Date Created :  16th, Jun 2022
Description  :  Class to find duplicate related Addresses for Accounts
**********************************************************************/

global class MHP_MemberAddressMergeBatch implements Database.Batchable<sObject> {
    private Map<Id, Account> accsMap;
    private Object[] keys;
    private Set<Object[]> alreadySeen = new Set<Object[]>();
    private Map<Id, Address__c> uniqueAddrs = new Map<Id, Address__c>();
    private Map<Id, Address__c> duplicateAddrs = new Map<Id, Address__c>();
    private Set<Id> mergedAccIds = new Set<Id>();
    private List<Account> accsToUpdate = new List<Account>();
    
    
    /*************************************************************************************
Method name : start
Params      : Database.BatchableContext bc
Return Type : Database.getQueryLocator(List of Accounts)
Description : To fetch all accounts with the RunAddressMerge__c field equals to TRUE.
**************************************************************************************/
    global Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator([SELECT Id, RunAddressMerge__c FROM Account WHERE RunAddressMerge__c = true]);
    }   
    
    
    /*************************************************************************************
Method name : execute
Params      : Database.BatchableContext bc, List<Account> AccList
Return Type : none.
Description : First, to delete the duplicate Related Account Addresses. After that,
it updates the field "RunAddressMerge__c" to false on the Acc record.	  
**************************************************************************************/    
    global void execute(Database.BatchableContext bc, List<Account> accList){
        
        accsMap = new Map<Id, Account>(accList);
        List<Address__c> addresses = [SELECT Id, StreetAddress1__c, StreetAddress2__c, City__c, State__c, PostalCode__c, CreatedDate, Account__c
                                      FROM Address__c WHERE Account__c IN:accsMap.keySet() ORDER BY CreatedDate DESC];
        
        for(Address__c addrs : addresses) {
            keys = new Object[]{addrs.StreetAddress1__c,addrs.StreetAddress2__c,addrs.City__c,addrs.State__c,addrs.PostalCode__c};   
                if (!alreadySeen.contains(keys)) {
                    uniqueAddrs.put(addrs.Id, addrs);
                    alreadySeen.add(keys);
                }else{
                    duplicateAddrs.put(addrs.Id, addrs);
                    mergedAccIds.add(addrs.Account__c);
                }
        }
        delete duplicateAddrs.values();
        
        Map<Id, Account> mergedAccsMap = new Map<Id, Account>([SELECT Id, RunAddressMerge__c FROM Account WHERE Id IN:mergedAccIds]);
        for(Account accs : mergedAccsMap.values()){
            accs.RunAddressMerge__c = false;
            accsToUpdate.add(accs);
        }
        update accsToUpdate;
    }
    
    
    /*************************************************************************************
Method name : finish
Params      : Database.BatchableContext bc
Return Type : none.
Description : This is a mandatory method for the class. No further Steps on this method.
**************************************************************************************/ 
    global void finish(Database.BatchableContext bc){
        System.debug('No further Steps');
    }
}