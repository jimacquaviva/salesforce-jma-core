@isTest
public class CareDiagnosisTriggerTest {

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

        Id crdRecordTypeId = Schema.SObjectType.CareDiagnosis.getRecordTypeInfosByName().get('Authorization Request').getRecordTypeId();
        CareDiagnosis cd = new CareDiagnosis();
        cd.RecordTypeId = crdRecordTypeId;
        cd.CareRequestId = cr.Id;
        cd.CareRequestCaseId = caseRecord.Id;
        cd.Name = 'CD';
        insert cd;
    }
    
}