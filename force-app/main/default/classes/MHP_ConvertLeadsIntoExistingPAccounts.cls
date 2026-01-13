/***************************************************************
Author       :  Silverline
Class Name   :  MHP_ConvertLeadsIntoExistingPAccounts
Date Created :  04th May 2022
Description  :  Logic to Merge duplicate Lead into an Existing Person Account(Converted Lead).
***************************************************************/

public class MHP_ConvertLeadsIntoExistingPAccounts{
    
    @InvocableMethod
    public static void LeadAssigned(List<Id> leadIds){
        
        Set<Id> ids = new Set<Id>();
        
        For(Id ldId : leadIds){ 
            ids.add(ldId);
        }
        
        List<Lead> lead = [SELECT Id, FirstName, LastName, Email, PostalCode, Street FROM Lead WHERE Id IN: ids LIMIT 1];
        
        List<Account> existingAcc = [SELECT Id FROM Account WHERE FirstName =:lead[0].FirstName AND LastName=:lead[0].LastName AND PersonEmail=:lead[0].Email 
                               AND PersonMailingPostalCode=:lead[0].PostalCode AND PersonMailingStreet=:lead[0].Street];   
        Contact existingContact = [SELECT Id FROM Contact WHERE AccountId =: existingAcc[0].Id];
        LeadStatus convertStatus = [SELECT Id, ApiName  FROM LeadStatus WHERE IsConverted=true LIMIT 1]; 
        
        If(existingAcc != Null){
            Database.LeadConvert leadConvert = new Database.LeadConvert();
            leadConvert.setLeadId(lead[0].Id);
            leadConvert.setAccountId(existingAcc[0].Id);
            leadConvert.setContactId(existingContact.Id);
            leadConvert.setDoNotCreateOpportunity(TRUE);
            leadConvert.setConvertedStatus(convertStatus.ApiName); 
            
            Database.LeadConvertResult lConvertResult = Database.convertLead(leadConvert);
            
            System.assert(lConvertResult.isSuccess());
        }
    }
}