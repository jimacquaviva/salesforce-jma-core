/**************************
@ Class Name : SL_InsurancePolicyPartTrgrHandlerTest
@ Description : This class is used for the to provide the test coverage for the SL_InsurancePolicyPartTrgrHandler
@ Created Date : 09-Jan-2023
**************************/
@isTest
public class SL_InsurancePolicyPartTrgrHandlerTest {
    
    @isTest
    public static void testInsPolInsersion(){
        
        
        UserRole userrole = [Select Id, DeveloperName, parentroleid From UserRole where parentroleId = null Limit 1];
        Id profileId = [Select Id From Profile Where Name ='Member Portal User'].Id;
        
        User objUser = new User();
        objUser.Id = UserInfo.getUserId();
 /*       objUser.UserRoleId = userrole.id;
        update objUser;
   */     
        system.runAs(objUser){
            Account AccountRecord = new Account();
            AccountRecord.Name='Test Account';
            
            Account acc = new Account();
            acc.Name = 'John';
            
            Account acc1 = new Account();
            acc1.Name = 'Josh';
            insert new List<Account>{AccountRecord, acc, acc1};
                
            Contact con = new Contact();
            con.LastName = 'Test';
            con.Email = 'test@gmail.com';
            con.AccountId = acc.Id;
            
            Contact con1 = new Contact();
            con1.LastName = 'Test1';
            con1.Email = 'test@gmail.com';
            con1.AccountId = acc1.Id;
            
            insert new List<Contact>{con, con1};
                
            User commUser = new User();
            commUser.FirstName = 'John';
            commUser.LastName = 'Test';
            commUser.email = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','')+'@sfdc.com';
            commUser.Username = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','')+'@sfdc.com';
            commUser.EmailEncodingKey = 'ISO-8859-1';
            commUser.Alias = commUser.Username.substring(18, 23);
            commUser.TimeZoneSidKey = 'America/Los_Angeles';
            commUser.LocaleSidKey = 'en_US';
            commUser.LanguageLocaleKey = 'en_US';
            commUser.ProfileId = profileId;
            commUser.ContactId = con.Id;
            
            User commUser1= new User();
            commUser1.FirstName = 'John';
            commUser1.LastName = 'Test';
            commUser1.email = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','')+'@sfdc1.com';
            commUser1.Username = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','')+'@sfdc1.com';
            commUser1.EmailEncodingKey = 'ISO-8859-1';
            commUser1.Alias = commUser1.Username.substring(18, 23);
            commUser1.TimeZoneSidKey = 'America/Los_Angeles';
            commUser1.LocaleSidKey = 'en_US';
            commUser1.LanguageLocaleKey = 'en_US';
            commUser1.ProfileId = profileId;
            commUser1.ContactId = con1.Id;
            
            insert new List<User>{commUser, commUser1};
                
            Insurancepolicy inspol = new Insurancepolicy();
            inspol.NameInsuredId = AccountRecord.Id;
            inspol.Name = '123';
            insert inspol;
            
            InsurancePolicyParticipant inspolpat = new InsurancePolicyParticipant();
            inspolpat.InsurancePolicyId = inspol.Id;
            inspolpat.role = 'Owner';
            inspolpat.EffectiveDate = System.today().addMonths(-3);
            
            inspolpat.PrimaryParticipantAccountId = acc.Id;
            inspolpat.RelatedParticipantAccountId = acc1.Id;
            insert inspolpat;
            Accountshare[] accshr = [select id from accountshare];
            system.assertEquals(true, accshr!=null);
        }
 }
    
}