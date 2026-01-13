/***************************************
@ Class Name: SL_InsurancePolicyParticipantTrgrHandler
@ Description: Handler for trigger SL_InsurancePolicyParticipant to create account share records.
@ Created By: Silverline
@ Created Date: 3rd January 2023
*****************************************/

public class SL_InsurancePolicyParticipantTrgrHandler extends SL_Trigger.baseHandler {   
    
    public static void addShareRecorrds(List<InsurancePolicyParticipant> lstParticipants, Map<Id, InsurancePolicyParticipant> mapOldParticipants){
    
        List<AccountShare> lstAccShare = new List<AccountShare>();
        List<InsurancePolicyParticipant> lstValPolPatiList = new List<InsurancePolicyParticipant>();
        set<Id> setAccIds = new set<Id>();
    
        if(!lstParticipants.isEmpty()){
    
            for(InsurancePolicyParticipant objIPP : lstParticipants){
    
                if(objIPP.isParticipantActive__c && objIPP.RelatedParticipantAccountId != null && objIPP.PrimaryParticipantAccountId != null){
    
                    setAccIds.add(objIpp.RelatedParticipantAccountId);
                    setAccIds.add(objIpp.PrimaryParticipantAccountId);
                    lstValPolPatiList.add(objIpp);    
                }
            }
        }
        
        if(!setAccIds.isEmpty()){
        
            Map<Id, Id> mapUserAccMapping = new Map<Id, Id>();
        
            for(User objUser : [SELECT Id, AccountId FROM User WHERE Profile.Name = 'Member Portal User' AND AccountId IN: setAccIds]){
                mapUserAccMapping.put(objUser.AccountId, objUser.Id);
            }
        
            if(!mapUserAccMapping.isEmpty()){
        
                for(InsurancePolicyParticipant objIPP : lstValPolPatiList){
        
                    // logic to be executed at the time of insertion or updation if RelatedParticipantAccountId or primaryparticipant is changed
                    if(mapOldParticipants == null || (mapOldParticipants.get(objIPP.Id).RelatedParticipantAccountId != objIPP.RelatedParticipantAccountId || mapOldParticipants.get(objIPP.Id).PrimaryParticipantAccountId != objIPP.PrimaryParticipantAccountId)){
        
                        if( mapUserAccMapping.containsKey(objIPP.PrimaryParticipantAccountId)){// sharing related account user and primary account user                        
                            lstAccShare.add(createShareRecords(objIPP.RelatedParticipantAccountId, mapUserAccMapping.get(objIPP.PrimaryParticipantAccountId)));
                        }
                    
                        if( mapUserAccMapping.containsKey(objIPP.RelatedParticipantAccountId)){
                            lstAccShare.add(createShareRecords(objIPP.PrimaryParticipantAccountId, mapUserAccMapping.get(objIPP.RelatedParticipantAccountId)));    
                        }
                    }
                }
            }
        }
        
        if(!lstAccShare.isEmpty()){
            upsert lstAccShare;
        }
    }
    
    static AccountShare createShareRecords(Id accId, Id UserId){
    
        return new AccountShare(UserOrGroupId = userId, AccountId = accId, AccountAccessLevel = 'Read',CaseAccessLevel = 'Read',OpportunityAccessLevel = 'None');
    }
}