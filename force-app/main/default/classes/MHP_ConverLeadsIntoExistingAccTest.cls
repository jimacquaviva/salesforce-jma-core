/***************************************************************
Author       :  Silverline
Class Name   :  MHP_ConverLeadsIntoExistingAccTest
Date Created :  13th May 2022
Description  :  Test class for the MHP_ConvertLeadsIntoExistingPAccounts class.
***************************************************************/
@isTest
public class MHP_ConverLeadsIntoExistingAccTest {
    
    @testsetup static void dataSetup(){
        Lead lead = new Lead();
        lead.FirstName = 'leadMerged';
        lead.LastName = 'lastN';
        lead.Email = 'noemail@gmail.com';
        lead.PostalCode = '10001';
        lead.Street = 'Sample';
        insert lead;
        
        Account acc = new Account();
        acc.FirstName = lead.FirstName;
        acc.LastName = lead.LastName;
        acc.PersonEmail = lead.Email;
        acc.PersonMailingPostalCode = lead.PostalCode;
        acc.PersonMailingStreet = lead.Street;
        acc.MailingCounty__pc = lead.Street;
        insert acc;
    }
    
    
    @isTest
    public static void LeadAssignedTest(){

        List<Lead> leads = [SELECT Id FROM Lead WHERE FirstName = 'leadMerged'];
        List<Id> leadIds = new List<Id>();
        
        for(Lead leadMerged : leads){
            leadIds.add(leadMerged.Id);
        }

        Test.startTest();
        MHP_ConvertLeadsIntoExistingPAccounts.LeadAssigned(leadIds);
        Test.stopTest();
    }
}