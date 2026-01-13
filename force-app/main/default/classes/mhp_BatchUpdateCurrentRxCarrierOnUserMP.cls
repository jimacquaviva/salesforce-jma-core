/**********************************************************************
Author       :  Silverline
Class Name   :  mhp_BatchUpdateCurrentRxCarrierOnUserMP
Date Created :  17th, Oct 2022
Description  :  Class to update Current Rx Carrier on User for Member Portal User
**********************************************************************/
global with sharing class mhp_BatchUpdateCurrentRxCarrierOnUserMP implements Database.Batchable<sObject> {
 
    /*************************************************************************************
    Method name : start
    Params      : Database.BatchableContext bc
    Return Type : Database.getQueryLocator(List of Users)
    Description : To fetch all Member Portal User.
    **************************************************************************************/
    global Database.QueryLocator start(Database.BatchableContext bc) {
    
        return Database.getQueryLocator([   SELECT Id, Contact.AccountId, CurrentRxCarrier__c, Profile.Name 
                                            FROM User 
                                            WHERE Profile.Name = 'Member Portal User' 
                                            AND IsActive = true
                                       ]);
    } 
    
    /*************************************************************************************
    Method name : execute
    Params      : Database.BatchableContext bc, List<User> userList
    Return Type : none.
    Description : to update CurrentRxCarrier__c on User (only member portal user) with user's policy's product's Rx Carrier
    **************************************************************************************/
    global void execute(Database.BatchableContext bc, List<User> userList) {
    
        List<Id> AccIds = new List<Id>();
        List<User> listOfUpdateUser = new List<User>();
        
        Map<Id, String> mapAccIdToCarrierId = new  Map<Id, String>();
            
        for(User userRecoord : userList) {
            AccIds.add(userRecoord.Contact.AccountId);
        }
        
        if(!AccIds.isEmpty()) {
        
            for(InsurancePolicyParticipant participant : [    SELECT id, primaryparticipantaccountid, insurancepolicy.Product.RxCarrier__c 
                                                                FROM InsurancePolicyParticipant 
                                                                WHERE PrimaryParticipantAccountId IN:AccIds 
                                                                AND IsActiveParticipant = true
                                                            ]) {
                                                            
                if(participant.insurancepolicy.Product.RxCarrier__c != null) {
                    mapAccIdToCarrierId.put(participant.PrimaryParticipantAccountId , participant.insurancepolicy.Product.RxCarrier__c);
                }
            }
            
            if(!mapAccIdToCarrierId.isEmpty()) {
            
                for(User updateUserRecord : userList) {
                
                    if(mapAccIdToCarrierId.containsKey(updateUserRecord.Contact.AccountId)) {
                    
                        if(updateUserRecord.CurrentRxCarrier__c != mapAccIdToCarrierId.get(updateUserRecord.Contact.AccountId)) {
                        
                            updateUserRecord.CurrentRxCarrier__c  = mapAccIdToCarrierId.get(updateUserRecord.Contact.AccountId);
                            listOfUpdateUser.add(updateUserRecord);
                        }
                    }
                }
                
                if(!listOfUpdateUser.isEmpty())    
                    update listOfUpdateUser;
            }
        }
    }

    /*************************************************************************************
    Method name : finish
    Params      : Database.BatchableContext bc
    Return Type : none.
    Description : This is a mandatory method for the class. No further Steps on this method.
    **************************************************************************************/ 
    global void finish(Database.BatchableContext bc){}

}