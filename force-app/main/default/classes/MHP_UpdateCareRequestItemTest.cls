/**********************************************************************
Author       :  Silverline
Class Name   :  MHP_UpdateCareRequestItem
Date Created :  19th, Sep 2022
Description  :  Test Class to update Procedure Code and Diagnosis Code fields on Care Request Item and Care Diagnosis by running on System Instance.
                This class is called from IP mhpIP_CreateCaseForCreateAuthFlowPP.
                Parameter passed = Array of Care Request Item and Care Diagnosis records and Case Id created.
**********************************************************************/
@isTest
public class MHP_UpdateCareRequestItemTest {
@testsetup static void dataSetup(){
        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Prior Auth').getRecordTypeId();
        Case caseRecord = new Case();
        caseRecord.RecordTypeId = caseRecordTypeId;
        caseRecord.Status = 'New';
        caseRecord.Origin = 'Email';
        insert caseRecord;

        Id crRecordTypeId = Schema.SObjectType.CareRequest.getRecordTypeInfosByName().get('Prior Auth').getRecordTypeId();
        CareRequest cr = new CareRequest();
        cr.RecordTypeId = crRecordTypeId;
        cr.Name = 'Care Request 1';
        cr.CareRequestCaseId = caseRecord.Id;
        cr.MemberIdentificationNumber = 'MemberIdentificationNumber123';
        insert cr;
        
        HealthcareDiagnosis Diagnosis = new HealthcareDiagnosis();
        Diagnosis.Name = 'Test Diagnosis Code';
        insert Diagnosis;
        
        HealthcareProcedure Procedure = new HealthcareProcedure();
        Procedure.Name = 'Test Procedure Code';
        insert Procedure;

        Id criRecordTypeId = Schema.SObjectType.CareRequestItem.getRecordTypeInfosByName().get('Prior Auth').getRecordTypeId();
        CareRequestItem cri = new CareRequestItem();
        cri.RecordTypeId = criRecordTypeId;
        cri.CareRequestId = cr.Id;
        cri.CareRequestCaseId = caseRecord.Id;
        cri.Name = 'CRI 1';
        cri.ProcedureCode__C = 'Pro Code';
        insert cri;
        
        Id cdRecordTypeId = Schema.SObjectType.CareDiagnosis.getRecordTypeInfosByName().get('Prior Auth').getRecordTypeId();
        CareDiagnosis cd = new CareDiagnosis();
        cd.RecordTypeId = cdRecordTypeId ;
        cd.CareRequestId = cr.Id;
        cd.CareRequestCaseId = caseRecord.Id;
        cd.Name = 'CD 1';
        cd.DiagnosisCode__c = 'Diag Code';
        insert cd;

       

        Id providerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Provider').getRecordTypeId();
        Account acc= new Account();
        acc.lastName = 'new 1';
        acc.RecordTypeId = providerRecordTypeId;
        acc.MHPProviderID__c = 'test1';
        insert acc;

    }
    
     @isTest
    public static void fieldUpdateTest(){
        List<CareRequestItem> cri = [SELECT Id, ProcedureCode__c FROM CareRequestItem  WHERE Name  = 'CRI 1'];
        List<CareDiagnosis> cd = [SELECT Id, DiagnosisCode__c  FROM CareDiagnosis WHERE Name  = 'CD 1'];
        Id caseId = [SELECT Id FROM Case WHERE Status = 'New'].Id;
        Map<String,Object> mapAllInputs = new Map<String,Object>();
        mapAllInputs.put('CRIList', (Object)cri);
        mapAllInputs.put('CDList',(Object)cd);
        mapAllInputs.put('CaseID',(Object)caseId);

        Id criId = [SELECT Id FROM CareRequest WHERE Name = 'Care Request 1'].Id;
        mapAllInputs.put('CareRequestId',(Object)criId);
        
        Id accId = [SELECT Id FROM Account WHERE MHPProviderID__c = 'test1'].Id;
        mapAllInputs.put('servicingProviderId',(Object)accId);
        mapAllInputs.put('referringProviderId',(Object)accId);
        // mapAllInputs.put('isSelectedProovider','Provider');


        mapAllInputs.put('profile','Administrative Provider Portal User');
        Map<String,Object> mapLists = new Map<String,Object>();
        mapLists.put('Lists', (Object)mapAllInputs);
        Map<String,Object> outMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        Test.startTest();
        boolean invokeFun = MHP_UpdateCareRequestItem.invokeMethod('updateCRI', mapLists , outMap, options);
        Test.stopTest();
        System.Assert(invokeFun == true, 'updateCRI is not called');
        List<Case>  caseRecord = [SELECT Id, iqmrs__InterQual_Codes_Evaluated__c FROM Case WHERE Status = 'New'];
        System.Assert(caseRecord[0].iqmrs__InterQual_Codes_Evaluated__c != '', 'Case is updated!');
    }
}