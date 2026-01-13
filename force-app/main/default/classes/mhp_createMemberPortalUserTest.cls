@isTest
public with sharing class mhp_createMemberPortalUserTest {
   

    /***************************************************************
    Method name : invokeAddRowNumberMethodSuccess
    Param 1     : No Params.
    Return Type : void
    Description : coverage of positive scenario of Apex class mhp_createMemberPortalUser which creates User from Registartion Process.
    ***************************************************************/
    @isTest
    public static void invokeAddRowNumberMethodSuccess(){
        
        Test.startTest();
        //CReating Test Record
        Id memberRecordType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Member').getRecordTypeId();
        Account acc = new Account( RecordtypeId = memberRecordType , FirstName = 'Test1' , LastName = 'Test Last' );
        insert acc;
        Map<String, Object> testOutPut = new Map<String, Object>();
        Map<String, Object> testInPut = new Map<String, Object>();
        testInput.put('AccountId', acc.Id);
        testInput.put('ContactId', acc.personContactId);
        testInput.put('FirstName', acc.FirstName);
        testInput.put('LastName', acc.LastName);
        testInput.put('UserName', 'sample@email.com');
        testInput.put('Email', 'sample@email.com');
        testInput.put('Password', 'ABCabc!@#123');

        Map<String, Object> testOptions = new Map<String, Object>();

        //Calling Apex Class for Test coverage
        mhp_createMemberPortalUser obj = new mhp_createMemberPortalUser();
        	Object addRowNumberToTableResult = obj.invokeMethod('createUser', testInPut, testOutPut , testOptions);        	
            System.assertEquals(true, addRowNumberToTableResult);
        Test.stopTest();
    }
}