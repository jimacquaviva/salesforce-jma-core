/***************************************************************
Author       :  Silverline
Class Name   :  MHP_MemberAddressMergeBatchTest
Date Created :  22nd, Jun 2022
Description  :  Test class for the MHP_MemberAddressMergeBatch class.
***************************************************************/

@isTest
public class MHP_MemberAddressMergeBatchTest{
    
    @isTest
    public static void executeTest(){
        
        Account accs = new Account();
        accs.Name = 'Test Acc';
        accs.RunAddressMerge__c = true;
        insert accs;
        
        Address__c newAddrs1 = new Address__c();
        newAddrs1.Account__c = accs.Id;
        newAddrs1.StreetAddress1__c = 'Sample Street 1';
        newAddrs1.StreetAddress2__c = 'Sample Street 2';
        
        Address__c newAddrs2 = new Address__c();
        newAddrs2.Account__c = accs.Id;
        newAddrs2.StreetAddress1__c = 'Sample Street 1';
        newAddrs2.StreetAddress2__c = 'Sample Street 2';
        
        insert newAddrs1;
        insert newAddrs2;
        
        Test.startTest();
        MHP_MemberAddressMergeBatch bt = new MHP_MemberAddressMergeBatch();
        Database.executeBatch(bt);
        Test.stopTest();
        
        System.assertEquals(accs.RunAddressMerge__c=false, accs.RunAddressMerge__c);
    }
}