@isTest
public class CareRequestItemTriggerTest {

    @isTest
    static void testCalculateDiagnosticServiceFields() {
        
        Id caseRecordTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('Authorization Request').getRecordTypeId();
        Case caseRecord = new Case();
        caseRecord.RecordTypeId = caseRecordTypeId;
        caseRecord.Status = 'New';
        caseRecord.Origin = 'Email';
        insert caseRecord;

        Id crRecordTypeId = Schema.SObjectType.CareRequest.getRecordTypeInfosByName().get('Authorization Request').getRecordTypeId();
        CareRequest cr = new CareRequest();
        cr.RecordTypeId = crRecordTypeId;
        cr.Name = 'Care Request 1';
        cr.CareRequestCaseId = caseRecord.Id;
        cr.MemberIdentificationNumber = 'MemberIdentificationNumber123';
        insert cr;

        Id criRecordTypeId = Schema.SObjectType.CareRequestItem.getRecordTypeInfosByName().get('Authorization Request').getRecordTypeId();
        CareRequestItem cri = new CareRequestItem();
        cri.RecordTypeId = criRecordTypeId;
        cri.CareRequestId = cr.Id;
        cri.CareRequestCaseId = caseRecord.Id;
        cri.Name = 'CRI';
        insert cri;
    }
    
}