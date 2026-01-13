/**********************************************************************
Author       :  Silverline
Class Name   :  mhp_UpsertCase
Date Created :  30th, Nov 2022
Description  :  TestClass to Update case accountId and ContactId
**********************************************************************/
@isTest
public class mhp_UpsertCaseTest {
@testsetup static void dataSetup(){
        Case caseRecord = new Case();
        caseRecord.Status = 'New';
        caseRecord.Origin = 'Email';
        insert caseRecord;
        Account AccountRecord = new Account();
        AccountRecord.Name='Test Account';
        insert AccountRecord;
        
        Contact contRecord = new Contact();
        contRecord.FirstName='Test';
        contRecord.LastName='Test';
        contRecord.Accountid= AccountRecord.id;
        insert contRecord;
        }
    
        
      @isTest
    public static void fieldUpdateTest(){
        Id CaseId = [SELECT Id FROM Case WHERE Status = 'New'].Id;
        Id accId = [SELECT Id FROM Account WHERE Name = 'Test Account' ].Id;
        Id contactId = [SELECT Id FROM Contact WHERE Accountid = : accId].Id;
        Map<String,Object> mapAllInputs = new Map<String,Object>();
        mapAllInputs.put('CaseID',CaseId);
        mapAllInputs.put('AccountId',accId);
        mapAllInputs.put('ContactId',contactId);
        Map<String,Object> mapLists = new Map<String,Object>();
        mapLists.put('Lists', mapAllInputs);
    
        Map<String,Object> outMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        Test.startTest();
        boolean invokeFun = mhp_UpsertCase.invokeMethod('updateCase', mapLists , outMap, options);
        Test.stopTest();
        
        System.Assert(invokeFun == true, 'updateCase is not called');
        
        Case objUpdatedCase = [SELECT AccountId, ContactId FROM Case WHERE id= :CaseId];
        Id  AccountId = [SELECT Id FROM Account WHERE Name = 'Test Account'].Id;
        Id  contId= [SELECT Id FROM Contact WHERE FirstName = 'Test'].Id;
        system.assertEquals(AccountId, objUpdatedCase.AccountId); 
        system.assertEquals(contId, objUpdatedCase.ContactId); 
    }
}