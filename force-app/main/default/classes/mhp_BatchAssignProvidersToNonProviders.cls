/**********************************************************************
Author       :  Silverline
Class Name   :  mhp_BatchAssignProvidersToNonProviders
Date Created :  24 Nov, 2022
Description  :  Class to create Account Assignment and also to share the Provider records with Non Providers.
**********************************************************************/
public with sharing class mhp_BatchAssignProvidersToNonProviders implements Database.Batchable<sObject> {

    Id providerRecTypeId, nonProviderRecTypeId, corporateFacilityRecTypeId, networkFacilityRecTypeId, porgFacilityRecTypeId, facilityRecTypeId, vendorAccountRecTypeId;

    /*************************************************************************************
    Constructor Name    : mhp_BatchAssignProvidersToNonProviders
    Params              : None
    Description         : Initialize the variables. 
    **************************************************************************************/
    public mhp_BatchAssignProvidersToNonProviders() {

        //This will return a map containing all the recordtype developer names on the Account.
        Map<String, Schema.RecordTypeInfo> mapAccRecTypeDevNameToRecTypetInfo = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();

        //Get the Record Type Id by passing the developer name.
        providerRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('Provider').getRecordTypeId();
        nonProviderRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('Non_Provider').getRecordTypeId();
        corporateFacilityRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('Corporate_Facility').getRecordTypeId();
        networkFacilityRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('Network_Facility').getRecordTypeId();
        porgFacilityRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('POrg_Facility').getRecordTypeId();
        facilityRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('Facility').getRecordTypeId();
        vendorAccountRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('Vendor_Account').getRecordTypeId();
    }

    /*************************************************************************************
    Method name : start
    Params      : Database.BatchableContext bc
    Return Type : Database.getQueryLocator(List of Accounts)
    Description : Fetch the Non Provider accounts.
    **************************************************************************************/
    public Database.QueryLocator start(Database.BatchableContext bc) {
        
        //Fetch the Non Provider accounts only if Provider Hierarchy Assignment is popuated and they belong to either Corporate, Network, Vendor, or Facility Account type.
        return Database.getQueryLocator([   SELECT ProviderHierarchyAssignment__c, ProviderHierarchyAssignment__r.RecordTypeId
                                            FROM Account 
                                            WHERE RecordTypeId = :nonProviderRecTypeId
                                            AND ProviderHierarchyAssignment__c != null
                                            AND (ProviderHierarchyAssignment__r.RecordTypeId = :corporateFacilityRecTypeId 
                                                OR ProviderHierarchyAssignment__r.RecordTypeId = :networkFacilityRecTypeId 
                                                OR ProviderHierarchyAssignment__r.RecordTypeId = :porgFacilityRecTypeId 
                                                OR ProviderHierarchyAssignment__r.RecordTypeId = :vendorAccountRecTypeId)
                                       ]);
    }

    /*************************************************************************************
    Method name : execute
    Params      : Database.BatchableContext bc, List<Account> lstNonProviderAccounts
    Return Type : void
    Description : Run through the Account hierarchy and find the related providers for a Non Provider Account.
    **************************************************************************************/
    public void execute(Database.BatchableContext bc, List<Account> lstNonProviderAccounts) {

        Set<Id> setCorporateFacilityRecIds = new Set<Id>();
        Set<Id> setNetworkFacilityRecIds = new Set<Id>();
        Set<Id> setPOrgFacilityRecIds = new Set<Id>();
        Set<Id> setFacilityRecIds = new Set<Id>();
        Set<Id> setVendorAccRecIds = new Set<Id>();
        Set<Id> setExistingProviderRecIds = new Set<Id>();

        List<AccountAssignment__c> lstAccountAssignmentsToBeCreated = new List<AccountAssignment__c>();
        List<AccountAssignment__c> lstAccountAssignmentsToBeDeleted = new List<AccountAssignment__c>();
        List<AccountShare> lstAccountShareToBeCreated = new List<AccountShare>();
        List<AccountShare> lstAccountShareToBeDeleted = new List<AccountShare>();
        List<Account> lstNonProviderAccountsToBeUpdated = new List<Account>();

        Map<Id, Id> mapNonProviderIdToUserId = new Map<Id, Id>();
        Map<Id, Set<Id>> mapHierarchyAccIdToSetProviderIds = new Map<Id, Set<Id>>();
        Map<Id, List<Vendor_Contracted_Account__c>> mapFacilityAccIdToLstVendorContAcc = new Map<Id, List<Vendor_Contracted_Account__c>>();

        Boolean isSelectedProviderIdUpdated;

        //Non-Providers can be assigned at the Corporate level, Network level, Vendor Level, or POrg Level.
        //Based on the above record types, store their account ids in seperate sets, which will be later used to identify which Provider will be assigned to which Non Provider.
        for(Account objAcc : lstNonProviderAccounts) {

            if(objAcc.ProviderHierarchyAssignment__r.RecordTypeId == corporateFacilityRecTypeId)
                setCorporateFacilityRecIds.add(objAcc.ProviderHierarchyAssignment__c);
            else if(objAcc.ProviderHierarchyAssignment__r.RecordTypeId == networkFacilityRecTypeId)
                setNetworkFacilityRecIds.add(objAcc.ProviderHierarchyAssignment__c);
            else if(objAcc.ProviderHierarchyAssignment__r.RecordTypeId == vendorAccountRecTypeId)
                setVendorAccRecIds.add(objAcc.ProviderHierarchyAssignment__c);
            else if(objAcc.ProviderHierarchyAssignment__r.RecordTypeId == porgFacilityRecTypeId)
                setPOrgFacilityRecIds.add(objAcc.ProviderHierarchyAssignment__c);
        }

        //As the Non-Providers can't be assigned at the SubNetwork level, we have to get all of the remaining Vendors under the SubNetwork Accounts too.
        //Fetch the Vendor accounts by passing network account ids.
        if(!setNetworkFacilityRecIds.isEmpty() || !setCorporateFacilityRecIds.isEmpty()) {
            
            for(Account objVendorAcc : [    SELECT Id
                                            FROM Account
                                            WHERE Parent.ParentId IN :setNetworkFacilityRecIds
                                            OR Parent.Parent.ParentId IN :setCorporateFacilityRecIds
                                        ]) {
                
                //Use the same set used above for Vendor to store all the vendor ids into one set.
                setVendorAccRecIds.add(objVendorAcc.Id);
            }
        }

        //Fetch the Vendor Contracted Account Records under the above Vendor to get all of the Providers or the Facilities linked to them.
        if(!setVendorAccRecIds.isEmpty()) {

            for(Vendor_Contracted_Account__c objVendorContractedAcc : [ SELECT Facility_Provider__c, Facility_Provider__r.RecordTypeId, Vendor__c, Vendor__r.Parent.ParentId, Vendor__r.Parent.Parent.ParentId
                                                                        FROM Vendor_Contracted_Account__c
                                                                        WHERE Vendor__c IN :setVendorAccRecIds
                                                                        AND Facility_Provider__c != null
                                                                    ]) {
                
                //If Vendor Contracted Account is linked to Provider, then get that Provider directly.
                if(objVendorContractedAcc.Facility_Provider__r.RecordTypeId == providerRecTypeId) {

                    //Here we will frame a map to link the Vendor/NetworkFacility/Corporate Account ids with Provider account ids so that later we can link those providers with the non providers by matching the ProviderHierarchyAssignment on them.
                    if(setVendorAccRecIds.contains(objVendorContractedAcc.Vendor__c)) {

                        if(mapHierarchyAccIdToSetProviderIds.containsKey(objVendorContractedAcc.Vendor__c))
                            mapHierarchyAccIdToSetProviderIds.get(objVendorContractedAcc.Vendor__c).add(objVendorContractedAcc.Facility_Provider__c);
                        else
                            mapHierarchyAccIdToSetProviderIds.put(objVendorContractedAcc.Vendor__c, new Set<Id>{objVendorContractedAcc.Facility_Provider__c});
                    }

                    if(setNetworkFacilityRecIds.contains(objVendorContractedAcc.Vendor__r.Parent.ParentId)) {

                        if(mapHierarchyAccIdToSetProviderIds.containsKey(objVendorContractedAcc.Vendor__r.Parent.ParentId))
                            mapHierarchyAccIdToSetProviderIds.get(objVendorContractedAcc.Vendor__r.Parent.ParentId).add(objVendorContractedAcc.Facility_Provider__c);
                        else
                            mapHierarchyAccIdToSetProviderIds.put(objVendorContractedAcc.Vendor__r.Parent.ParentId, new Set<Id>{objVendorContractedAcc.Facility_Provider__c});
                    }

                    if(setCorporateFacilityRecIds.contains(objVendorContractedAcc.Vendor__r.Parent.Parent.ParentId)) {

                        if(mapHierarchyAccIdToSetProviderIds.containsKey(objVendorContractedAcc.Vendor__r.Parent.Parent.ParentId))
                            mapHierarchyAccIdToSetProviderIds.get(objVendorContractedAcc.Vendor__r.Parent.Parent.ParentId).add(objVendorContractedAcc.Facility_Provider__c);
                        else
                            mapHierarchyAccIdToSetProviderIds.put(objVendorContractedAcc.Vendor__r.Parent.Parent.ParentId, new Set<Id>{objVendorContractedAcc.Facility_Provider__c});
                    }

                } //If Vendor Contracted Account is linked to Facility, then get that Provider from the Healthcare Practitioner Facility later.
                else if(objVendorContractedAcc.Facility_Provider__r.RecordTypeId == facilityRecTypeId) {

                    //Here we will frame a map to link the Facility Account ids with Vendor Contracted Account records so that later we can link those records with the Providers via Healthcare Practitioner Facility.
                    //Map is mainly used to connect Facility on the Vendor Contracted Account with Vendor/Network/Corporate Accounts.
                    if(mapFacilityAccIdToLstVendorContAcc.containsKey(objVendorContractedAcc.Facility_Provider__c))
                        mapFacilityAccIdToLstVendorContAcc.get(objVendorContractedAcc.Facility_Provider__c).add(objVendorContractedAcc);
                    else
                        mapFacilityAccIdToLstVendorContAcc.put(objVendorContractedAcc.Facility_Provider__c, new List<Vendor_Contracted_Account__c>{objVendorContractedAcc});
                }
            }
        }

        //Fetch the existing Account Assignment records under Non-Providers to delete them.
        for(AccountAssignment__c objAccAssign : [   SELECT AssignedAccount__c
                                                    FROM AccountAssignment__c
                                                    WHERE Account__c IN :lstNonProviderAccounts
                                                ]) {

            lstAccountAssignmentsToBeDeleted.add(objAccAssign);
            setExistingProviderRecIds.add(objAccAssign.AssignedAccount__c);
        }

        //Fetch the Healthcare practitioner facilities related to the facility by passing facility/network facility/corporate facility ids collected above and then get the Providers linked to them.
        for(HealthcarePractitionerFacility objHPF : [   SELECT Practitioner.AccountId, Practitioner.Account.RecordTypeId, AccountId, Account.ParentId, Account.Parent.ParentId, Account.Parent.Parent.ParentId
                                                        FROM HealthcarePractitionerFacility
                                                        WHERE PractitionerId != null
                                                        AND Practitioner.Account.RecordTypeId = :providerRecTypeId
                                                        AND AccountId != null
                                                        AND (Account.ParentId IN :setPOrgFacilityRecIds
                                                        OR AccountId IN :mapFacilityAccIdToLstVendorContAcc.keySet()
                                                        OR Account.Parent.ParentId IN :setNetworkFacilityRecIds
                                                        OR Account.Parent.Parent.ParentId IN :setCorporateFacilityRecIds)
                                                    ]) {
            
            //Here we will frame a map to link the POrg/Network Facility/Corporate Account ids with Provider account ids so that later we can link those providers with the non providers by matching the ProviderHierarchyAssignment on them.
            if(setPOrgFacilityRecIds.contains(objHPF.Account.ParentId)) {
                if(mapHierarchyAccIdToSetProviderIds.containsKey(objHPF.Account.ParentId))
                    mapHierarchyAccIdToSetProviderIds.get(objHPF.Account.ParentId).add(objHPF.Practitioner.AccountId);
                else
                    mapHierarchyAccIdToSetProviderIds.put(objHPF.Account.ParentId, new Set<Id>{objHPF.Practitioner.AccountId});
            }

            if(setNetworkFacilityRecIds.contains(objHPF.Account.Parent.ParentId)) {
                if(mapHierarchyAccIdToSetProviderIds.containsKey(objHPF.Account.Parent.ParentId))
                    mapHierarchyAccIdToSetProviderIds.get(objHPF.Account.Parent.ParentId).add(objHPF.Practitioner.AccountId);
                else
                    mapHierarchyAccIdToSetProviderIds.put(objHPF.Account.Parent.ParentId, new Set<Id>{objHPF.Practitioner.AccountId});
            }

            if(setCorporateFacilityRecIds.contains(objHPF.Account.Parent.Parent.ParentId)) {
                if(mapHierarchyAccIdToSetProviderIds.containsKey(objHPF.Account.Parent.Parent.ParentId))
                    mapHierarchyAccIdToSetProviderIds.get(objHPF.Account.Parent.Parent.ParentId).add(objHPF.Practitioner.AccountId);
                else
                    mapHierarchyAccIdToSetProviderIds.put(objHPF.Account.Parent.Parent.ParentId, new Set<Id>{objHPF.Practitioner.AccountId});
            }

            //Here we will frame a map to link the Facility Account ids with Vendor Contracted Account records so that later we can link those records with the Providers via Healthcare Practitioner Facility.
            if(mapFacilityAccIdToLstVendorContAcc.containsKey(objHPF.AccountId)) {

                for(Vendor_Contracted_Account__c objVendorContractedAcc : mapFacilityAccIdToLstVendorContAcc.get(objHPF.AccountId)) {

                    //Here we will frame a map to link the Vendor/Network Facility/Corporate Account ids with Provider account ids so that later we can link those providers with the non providers by matching the ProviderHierarchyAssignment on them.
                    if(setVendorAccRecIds.contains(objVendorContractedAcc.Vendor__c)) {

                        if(mapHierarchyAccIdToSetProviderIds.containsKey(objVendorContractedAcc.Vendor__c))
                            mapHierarchyAccIdToSetProviderIds.get(objVendorContractedAcc.Vendor__c).add(objHPF.Practitioner.AccountId);
                        else
                            mapHierarchyAccIdToSetProviderIds.put(objVendorContractedAcc.Vendor__c, new Set<Id>{objHPF.Practitioner.AccountId});
                    }
    
                    if(setNetworkFacilityRecIds.contains(objVendorContractedAcc.Vendor__r.Parent.ParentId)) {
    
                        if(mapHierarchyAccIdToSetProviderIds.containsKey(objVendorContractedAcc.Vendor__r.Parent.ParentId))
                            mapHierarchyAccIdToSetProviderIds.get(objVendorContractedAcc.Vendor__r.Parent.ParentId).add(objHPF.Practitioner.AccountId);
                        else
                            mapHierarchyAccIdToSetProviderIds.put(objVendorContractedAcc.Vendor__r.Parent.ParentId, new Set<Id>{objHPF.Practitioner.AccountId});
                    }
    
                    if(setCorporateFacilityRecIds.contains(objVendorContractedAcc.Vendor__r.Parent.Parent.ParentId)) {
    
                        if(mapHierarchyAccIdToSetProviderIds.containsKey(objVendorContractedAcc.Vendor__r.Parent.Parent.ParentId))
                            mapHierarchyAccIdToSetProviderIds.get(objVendorContractedAcc.Vendor__r.Parent.Parent.ParentId).add(objHPF.Practitioner.AccountId);
                        else
                            mapHierarchyAccIdToSetProviderIds.put(objVendorContractedAcc.Vendor__r.Parent.Parent.ParentId, new Set<Id>{objHPF.Practitioner.AccountId});
                    }
                }
            }
        }

        //Fetch the user id of the non-provider accounts.
        for(User objUser : [    SELECT AccountId
                                FROM User
                                WHERE AccountId IN :lstNonProviderAccounts
                            ]) {
            
            mapNonProviderIdToUserId.put(objUser.AccountId, objUser.Id);
        }

        //Fetch the existing Account share records that has to be deleted.
        //These are the account share records which are used to share the Providers with Non Providers.
        lstAccountShareToBeDeleted = [  SELECT Id
                                        FROM AccountShare
                                        WHERE AccountId IN :setExistingProviderRecIds
                                        AND UserOrGroupId IN :mapNonProviderIdToUserId.values()
                                    ];

        //Iterate over the Non Provider accounts again and identify which all Providers will be assigned to them.
        for(Account objAcc : lstNonProviderAccounts) {

            //Match the ProviderHierarchyAssignment on Non Provider and get all the Provider records that has to be linked with it.
            if(mapHierarchyAccIdToSetProviderIds.containsKey(objAcc.ProviderHierarchyAssignment__c)) {

                isSelectedProviderIdUpdated = false;

                for(Id providerId : mapHierarchyAccIdToSetProviderIds.get(objAcc.ProviderHierarchyAssignment__c)) {
                    
                    //Link Non Provider with Provider via AccountAssignment.
                    lstAccountAssignmentsToBeCreated.add(new AccountAssignment__c(Account__c = objAcc.Id, 
                                                                                AssignedAccount__c = providerId));
                                                                                
                    //Update the Non Provider Accounts with one of the Provider Id.
                    if(!isSelectedProviderIdUpdated) {
                        objAcc.SelectedProviderId__c = providerId;
                        isSelectedProviderIdUpdated = true;
                        lstNonProviderAccountsToBeUpdated.add(objAcc);
                    }

                    if(mapNonProviderIdToUserId.containsKey(objAcc.Id)) {

                        //Share Provider record with Non Provider.
                        lstAccountShareToBeCreated.add(new AccountShare(AccountId = providerId, 
                                                                        UserOrGroupId = mapNonProviderIdToUserId.get(objAcc.Id),
                                                                        AccountAccessLevel = 'Edit',                                                                         
                                                                        CaseAccessLevel = 'Edit', 
                                                                        //ContactAccessLevel = 'Edit',
                                                                        OpportunityAccessLevel = 'None'
                                                                        //RowCause = 'ProviderPortalAccountAssignment'
                                                                        ));
                    }
                }
            }
        }

        //Delete the existing Account Assignment and Account Share records and then create new ones. 
        //Also update the Non Provider Accounts with the Selected Provider Id.
        if(!lstAccountAssignmentsToBeDeleted.isEmpty())
            delete lstAccountAssignmentsToBeDeleted;
        if(!lstAccountShareToBeDeleted.isEmpty())
            delete lstAccountShareToBeDeleted;
        if(!lstAccountAssignmentsToBeCreated.isEmpty())
            insert lstAccountAssignmentsToBeCreated;
        if(!lstAccountShareToBeCreated.isEmpty())
            insert lstAccountShareToBeCreated;
        if(!lstNonProviderAccountsToBeUpdated.isEmpty())
            update lstNonProviderAccountsToBeUpdated;
    }

    /*************************************************************************************
    Method name : finish
    Params      : Database.BatchableContext bc
    Return Type : void
    Description : 
    **************************************************************************************/ 
    public void finish(Database.BatchableContext bc){}
}