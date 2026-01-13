/**********************************************************************
Author       :  Silverline
Class Name   :  MHP_MemberRosterFunctionTest
Date Created :  30th, Nov 2022
Description  :  TestClass for MHP_MemberRosterFunction
**********************************************************************/
@isTest
public class MHP_MemberRosterFunctionTest {
    @testsetup static void dataSetup(){
            String recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Provider').getRecordTypeId();
            
            Account newAccount = new Account( Salutation='Mr.', FirstName='Joe', LastName='Schmoe', RecordTypeId = recordTypeId);
            newAccount.POrg__c = 'P07';
            newAccount.pcporg__c = 'P07';
            insert newAccount;
            
            Account primaryAccount = new Account( Salutation='Mr.', FirstName='John', LastName='Schmoe', RecordTypeId = recordTypeId);
            primaryAccount.PrimaryCareProvider__pc = newAccount.Id;
            primaryAccount.DateOfRecertification__c = Date.today();
            primaryAccount.POrg__c = '123';
            primaryAccount.pcporg__c = '123';
            primaryAccount.PCPEffectiveDate__pc = Date.today();
            insert primaryAccount;
            
            Id PersonContactId = [Select PersonContactId from Account where Id=: newAccount.Id].PersonContactId; 
            Id primaryPersonContactId = [Select PersonContactId from Account where Id=: primaryAccount.Id].PersonContactId; 
           
            Insurancepolicy inspol = new Insurancepolicy();
            inspol.NameInsuredId = newAccount.Id;
            inspol.Name = '123';
            inspol.EffectiveDate=System.today();
            insert inspol;
            
            InsurancePolicyParticipant inspolpat = new InsurancePolicyParticipant();
            inspolpat.InsurancePolicyId = inspol.Id;
            inspolpat.EffectiveDate = System.today()-3;
            inspolpat.role = 'Owner';
            inspolpat.ExpirationDate = system.today()+10;
            inspolpat.PrimaryParticipantAccountId = primaryAccount.Id;
            insert inspolpat;

            InsurancePolicyParticipant inspolpatSecond = new InsurancePolicyParticipant();
            inspolpatSecond.InsurancePolicyId = inspol.Id;
            inspolpatSecond.EffectiveDate = System.today()-3;
            inspolpatSecond.role = 'Owner';
            inspolpatSecond.ExpirationDate = system.today()+10;
            inspolpatSecond.PrimaryParticipantAccountId = primaryAccount.Id;
            insert inspolpatSecond;
            
            HealthcarePractitionerFacility insFacility = new HealthcarePractitionerFacility();
            insFacility.practitionerid = PersonContactId;
            insFacility.AccountId = newAccount.Id;
            insFacility.Name ='Jeff Adams, NP-139 Medical Facility, P.C.';
            insFacility.IsActive = true;
            insert insFacility;
            
            HealthcarePractitionerFacility insFacilitySecond = new HealthcarePractitionerFacility();
            insFacilitySecond.practitionerid = PersonContactId;
            insFacilitySecond.AccountId = primaryAccount.Id;
            insFacilitySecond.Name ='Jeff Adams, NP-139 Medical Facility, P.C.';
            insFacilitySecond.IsActive = true;
            insert insFacilitySecond;
            
            
       
        }
        @isTest
        public static void memberRoster(){
        Id accId = [SELECT Id FROM Account WHERE FirstName = 'Joe' ].Id;
        String asOfDate = Date.today(). format();
        Decimal recordLimit = 5;
        String pastNinetyDate = Date.today().addDays(-90). format();
        
        Map<String,Object> mapAllInputs = new Map<String,Object>();
        mapAllInputs.put('userAccountId',accId);
        mapAllInputs.put('asOfDate',asOfDate);
        mapAllInputs.put('pastNinetyDate',pastNinetyDate);
        mapAllInputs.put('recordCount',recordLimit);
        Map<String,Object> mapLists = new Map<String,Object>();
        mapLists.put('Lists', mapAllInputs);
        Map<String,Object> outMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        
    
        Test.startTest();
        object invokeMemberRoster = MHP_MemberRosterFunction.invokeMethod('getMemberRoster', mapAllInputs , outMap, options);
            List<HealthcarePractitionerFacility> lstHP = [SELECT Id, IsActive FROM HealthcarePractitionerFacility];
            for(HealthcarePractitionerFacility objHP : lstHP){
                objHP.IsActive = false;
            }
            update lstHP;
        invokeMemberRoster = MHP_MemberRosterFunction.invokeMethod('getMemberRoster', mapAllInputs , outMap, options);
        Test.stopTest();
         System.Assert(invokeMemberRoster == true, 'Member Roster');
         
    }
}