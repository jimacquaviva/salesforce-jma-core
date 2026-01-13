/*----------------------------------------------------------
* Class Name   : SL_UserTriggerHandler
* Description  : Handler for trigger SL_MHP_UserTrigger.
* Created By   : Silverline
* Created On   : 22th October 2021
* Updated on   : 30 Dec, 2022
* ADO ticket   : 7281, 25127
----------------------------------------------------------*/
public without sharing class SL_UserTriggerHandler extends  SL_Trigger.baseHandler {
    
    /*------------------------------------------------------------
    * Method Name  : afterInsert
    * Description  : After User insertion get contact Id and call updateContact method to update contact field.
    ------------------------------------------------------------*/
    public override void afterInsert(map<Id, Sobject> mapNewUsers) {
        
        Map<Id, User> mapUsers = (Map<Id, User>) mapNewUsers;
        
        List<Contact> listContact = new List<Contact>();

        for(User objUser: mapUsers.values()) {
            
            if(objUser.ContactId != null) {
                listContact.add(new Contact(Id= objUser.ContactId,vlocity_ins__UserId__c= objUser.Id));
            }
        }
        
        updateUserLicense(mapNewUsers.values());
        shareInsRecords(mapNewUsers.values(), null);
        updateContact(JSON.serialize(listContact));
        addOrRemoveUserstoPG(mapNewUsers.values(), new Map<Id, User>());
        
    
    }
    
    //this methos is used to update the licence for the newly creating member portal users
    static void updateUserLicense(List<User> lstUsers){
       
        List<PackageLicense> lstPackageLicenses = [SELECT Id FROM PackageLicense WHERE NamespacePrefix = 'vlocity_ins'];
        List<UserPackageLicense> lstUserPackageLicense = new List<UserPackageLicense>();
        List<Profile> lstProfiles = [SELECT Id from profile WHERE Name = 'Member Portal User'];
    	
        if(!lstPackageLicenses.isEmpty() && !lstProfiles.isEmpty()) {

            Id profileId = lstProfiles[0].Id;

            for(User objUser : lstUsers){
                if(objUser.ProfileId == profileId){ 

                    lstUserPackageLicense.add(new UserPackageLicense(userId = objUser.Id, PackageLicenseId = lstPackageLicenses[0].Id));	 
                }
            }

            if(!lstUserPackageLicense.isEmpty()){
                insert lstUserPackageLicense; 
            }
        }
    }
    
    // this method is used to add user to public groups based on the profile and active status
    public override void afterUpdate(Map<Id, sObject> mapOldUsers, Map<Id, sObject> mapNewUsers) {
        
        List<User> lstNewUsers = (List<User>) mapNewUsers.values();
        Map<Id, User> mapOldUsr = (Map<Id, User>) mapOldUsers;
        
        addOrRemoveUserstoPG(lstNewUsers, mapOldUsr);
        
        shareInsRecords(lstNewUsers, mapOldUsr);
    }
    
    // this method is used to create the accountshare records    
    static void shareInsRecords(List<user> lstUsers, Map<Id, User> mapOldUsers) {
    
        set<Id> setAccIds = new set<Id>();
    
        Profile prf = [SELECT Id,Name from profile WHERE Profile.Name = 'Member Portal User'];
    
        for(User objUser : [SELECT Id, AccountId, profileId, Profile.Name FROM User WHERE Id IN: lstUsers]){
        
            if(objUser.ProfileId == prf.Id && objUser.AccountId != null && (mapOldUsers == null || (mapOldUsers.get(objUser.Id).ProfileId != objUser.ProfileId))){
        
                setAccIds.add(objUser.AccountId);                    
            }
        }
        if(!setAccIds.isEmpty()){
            invokeShareRecords(setAccIds);
        }
    }
    @future
    static void invokeSharerecords(set<Id> setAccIds){
        if(!setAccIds.isEmpty()){
        
            List<InsurancePolicyParticipant> lstRecs = [SELECT Id, RelatedParticipantAccountId, PrimaryParticipantAccountId,isParticipantActive__c 
                                                        FROM InsurancePolicyParticipant
                                                        WHERE isParticipantActive__c = TRUE 
                                                        AND (RelatedParticipantAccountId IN: setAccIds OR PrimaryParticipantAccountId IN: setAccIds)
                                                       ];
            if(!lstRecs.isEmpty()){
                SL_InsurancePolicyParticipantTrgrHandler.addShareRecorrds(lstRecs, null);
            }                                                       
        }
    }
    
    static void addOrRemoveUserstoPG(List<User> lstUser, Map<Id, User> mapOldUsers) {
        
        //Map to hold Key as the Grp Devname and values as the set of Ids to be added or removed
        Map<Id, Id> mapAddUserToGrp = new Map<Id, Id>();
        Map<Id, Id> mapRemUserFrmGrp = new Map<Id, Id>();
        Map<String, Id> mapProfileIds = new Map<String, Id>();
        
        for(Group objGrp : [    SELECT Id, DeveloperName 
                                FROM Group 
                                WHERE DeveloperName IN ('All_Providers', 'All_Non_Providers', 'All_Members', 'All_Brokers')
                           ]) {
                               
            if(objGrp.DeveloperName == 'All_Providers') {
                
                mapProfileIds.put('Provider Portal User', objGrp.Id);
                
            } else if(objGrp.DeveloperName == 'All_Non_Providers') {
                
                mapProfileIds.put('Administrative Provider Portal User', objGrp.Id);
                
            } else if(objGrp.DeveloperName == 'All_Members') {
                
                mapProfileIds.put('Member Portal User', objGrp.Id);
                
            } else if(objGrp.DeveloperName == 'All_Brokers') {
                
                mapProfileIds.put('Broker Portal User', objGrp.Id);
            }
        }
        
        Boolean boolCritMet = mapOldUsers.isEmpty();

        for(User objuser : lstUser) {

            User oldUser = mapOldUsers.get(objUser.Id);
            boolCritMet |= oldUser != null && (objUser.ProfileId != oldUser.ProfileId || objUser.isActive != oldUser.isActive);

            if(boolCritMet) {

                if(mapProfileIds.containsKey(objUser.Profile_Name__c)) {

                    if(objUser.isActive) {

                        mapAddUserToGrp.put(objUser.Id, mapProfileIds.get(objUser.Profile_Name__c));

                        if(oldUser != null && objUser.ProfileId != oldUser.ProfileId && mapProfileIds.containsKey(oldUser.Profile_Name__c)) {
                            mapRemUserFrmGrp.put(objUser.Id, mapProfileIds.get(oldUser.Profile_Name__c));
                        }

                    } else if(oldUser != null) {

                        mapRemUserFrmGrp.put(objUser.Id, mapProfileIds.get(oldUser.Profile_Name__c));
                    }  

                } else if(oldUser != null && mapProfileIds.containsKey(oldUser.Profile_Name__c) && objUser.isActive) {
                    mapRemUserFrmGrp.put(objUser.Id, mapProfileIds.get(oldUser.Profile_Name__c));
                }
            }
        }

        //To insert grp Members
        if(!mapAddUserToGrp.isEmpty()) {

            List<GroupMember> lstGMToInsert = new List<GroupMember>();

            for(Id objGPId : mapAddUserToGrp.keyset()) {
                
                GroupMember objGM = new GroupMember();
                objGM.UserOrGroupId = objGPId;
                obJGM.GroupId = mapAddUserToGrp.get(objGPId);
                lstGMToInsert.add(objGM);
            }
            if(!lstGMToInsert.isEmpty()){
                insert lstGMToInsert;
            }
        }
        
        //To remove grp Members
        if(!mapRemUserFrmGrp.isEmpty()){

            List<GroupMember> lstGMToRemove = new List<GroupMember>();

            for(GroupMember objGM : [SELECT Id, UserOrGroupId, GroupId FROM GroupMember WHERE GroupId IN: mapRemUserFrmGrp.values()]) {

                if(mapRemUserFrmGrp.containsKey(objGM.UserOrGroupId) && mapRemUserFrmGrp.get(objGM.UserOrGroupId) == objGM.GroupId) {
                    lstGMToRemove.add(objGM);
                }
            }
            
            if(!lstGMToRemove.isEmpty()) {
                delete lstGMToRemove;
            }
        }
    }
       
    /*----------------------------------------------------------
* Method Name  : updateContact
* Description  : Future Method. Update Contact related to User.
* Created By   : Pradnya Shetty
* Created On   : 22th October 2021
* ADO ticket   : 7281
----------------------------------------------------------*/
    @future
    public static void updateContact(String listContact) {
        
        update (List<Contact>) JSON.deserialize(listContact, List<Contact>.class);
    }
        
}