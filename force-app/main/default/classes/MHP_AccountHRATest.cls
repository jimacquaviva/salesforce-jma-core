/**********************************************************************
Author       :  Silverline
Class Name   :  MHP_AccountHRAHelper
Date Created :  6th, Sep 2022
Description  :  Class to update DateofHRACompletion__c field on account bypassing sharing rules
                This class is called from IP mhpIP_PostUserAnswers.
                Parameter passed = userAccountId
**********************************************************************/
@isTest
public class MHP_AccountHRATest {
    
    @testsetup static void dataSetup(){
    	Account acc = new Account();
        acc.FirstName = 'AccountJames';
        acc.LastName = 'HRA';
        insert acc;
    }
    @isTest
    public static void fieldUpdateTest(){
        Account accId = [SELECT Id, DateofHRACompletion__c, LastName FROM Account WHERE LastName = 'HRA'];
        Map<String,Object> mapAccId = new Map<String,Object>();
        mapAccId.put('userAccountId', (Object)accId.Id);
        Map<String,Object> outMap = new Map<String,Object>();
        Map<String,Object> options = new Map<String,Object>();
        Test.startTest();
        boolean invokeFun = MHP_AccountHRAHelper.invokeMethod('updateAccountForHRA', mapAccId, outMap, options);
        Test.stopTest();
        System.Assert(invokeFun == true, 'updateAccountForHRA is not called');
        Account accRecord = [SELECT Id, DateofHRACompletion__c, LastName FROM Account WHERE LastName = 'HRA'];
        System.Assert(accRecord.DateofHRACompletion__c == date.today(), 'Date of HRA is updated!');
    }
    
}