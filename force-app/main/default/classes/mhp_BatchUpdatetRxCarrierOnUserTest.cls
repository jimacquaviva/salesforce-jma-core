/**********************************************************************
Author       :  Silverline
Class Name   :  mhp_BatchUpdatetRxCarrierOnUserTest
Date Created :  17th, Oct 2022
Description  :  Test Class for Coverage of mhp_BatchUpdateCurrentRxCarrierOnUserMP and mhp_ScheduleUpdateRxCarrierOnUserMP
**********************************************************************/
@isTest 
private class mhp_BatchUpdatetRxCarrierOnUserTest {
     

    
/*************************************************************************************
Method name : testMethodBatchClass
Params      : None
Return Type : void
Description : Test Class for Coverage of mhp_BatchUpdateCurrentRxCarrierOnUserMP
**************************************************************************************/
    @isTest
     private static  void testMethodBatchClass() {        
        String recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Member').getRecordTypeId();
        Account a = new Account(RecordTypeId = recordTypeId, FirstName = 'TestPersonAccountFirst', LastName = 'TestPersonAccountLast', PersonEmail = 'test@user.com');
        insert a;
        Account acc = [Select PersonContactId From Account Where Id = :a.Id];
        System.debug('acc  -- > ' +acc);
        Profile memberPortalProfile = [SELECT Id FROM Profile WHERE Name = 'Member Portal User'];
        User u = new User(
            FirstName = 'TestFirstName',
            LastName = 'TestLastName',
            Email = 'test@user.com',
            Username = 'test@user.com',
            Alias = 'TestPA', 
            TimeZoneSidKey = 'GMT', 
            LocaleSidKey = 'en_US', 
            EmailEncodingKey = 'UTF-8', 
            ProfileId = memberPortalProfile .Id, 
            LanguageLocaleKey = 'en_US',
            ContactId = acc.PersonContactId);
        insert u;
    
         Account PolicyAcc = [SELECT Id,Name  FROM Account LIMIT 1];
         System.debug('Account Rec is  -- > ' +PolicyAcc);

         Product2 policyProduct = new Product2 (Name ='Insurance Policy Product', RxCarrier__c = '1234',MHPProductID__c = 'IPProd34');
         insert policyProduct;
         System.debug('InsurancePolicy Product -- > ' +policyProduct);

        InsurancePolicy insurancePolicyRec = new InsurancePolicy(Name = '123454679' ,PolicyName='Test Policy Name ', Status = 'In Force' , NameInsuredId = PolicyAcc.Id , ProductId = policyProduct.Id);
        
        insert insurancePolicyRec;
        
        System.debug('InsurancePolicy Record -- > ' +insurancePolicyRec);
            
        insert new InsurancePolicyParticipant(Role = 'Subscriber' , InsurancePolicyId= insurancePolicyRec.Id,PrimaryParticipantAccountId = acc.Id , IsActiveParticipant = true);
         

        Test.startTest();  
        mhp_BatchUpdateCurrentRxCarrierOnUserMP obj = new mhp_BatchUpdateCurrentRxCarrierOnUserMP();
        DataBase.executeBatch(obj); 

        Test.stopTest();
        
        System.assertEquals(u.CurrentRxCarrier__c, '1234');
    }
    /*************************************************************************************
    Method name : testMethodScheduleClass
    Params      : None
    Return Type : void
    Description : Test Class for Coverage of mhp_ScheduleUpdateRxCarrierOnUserMP
    **************************************************************************************/
    @isTest
    private static void testMethodScheduleClass() {
        Test.startTest();
        mhp_ScheduleUpdateRxCarrierOnUserMP testsche = new mhp_ScheduleUpdateRxCarrierOnUserMP();
        String sch = '0 0 23 * * ?';
        system.schedule('Test status Check', sch, testsche );
        Test.stopTest();
    }
}