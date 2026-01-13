/*----------------------------------------------------------
 * Class Name   : SL_UserTriggerHandler_Test
 * Description  : Test class for trigger SL_MHP_UserTrigger.
 * Created By   : Pradnya Shetty
 * Created On   : 26th October 2021
 * ADO ticket	: 7281
----------------------------------------------------------*/
@isTest
public class SL_UserTriggerHandler_Test {
    /*------------------------------------------------------------
     * Method Name  : testDatasetup
     * Description  : testSetup method. Setup data for test class.
     * Created By   : Pradnya Shetty
     * Created On   : 26th October 2021
     * ADO ticket	: 7281
	------------------------------------------------------------*/
    @testSetup
    static void testDatasetup(){ 
        
    	
        
     	Profile profile = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        UserRole userrole = [Select Id, DeveloperName From UserRole WHERE ParentRoleId = NULL  Limit 1];

        System.runAs(new User(Id=UserInfo.getUserId())){
            User adminUser = new User(Alias = 'sltst',
                                      Email='sltestuser@example.com', 
                                      UserName='sltestuser@example.com', 
                                      EmailEncodingKey='UTF-8', 
                                      LastName='SL Admin User', 
                                      UserRoleID = userrole.id,
                                      LanguageLocaleKey='en_US', 
                                      LocaleSidKey='en_US', 
                                      ProfileId = profile.Id, 
                                      TimeZoneSidKey='America/Los_Angeles');
            insert adminUser;
        }

    }
    
    /*------------------------------------------------------------
     * Method Name  : testUserInsersion
     * Description  : Test if Contact User is inserted Contact 
     				  vlocity_ins__UserId__c field is updated.
     * Created By   : Pradnya Shetty
     * Created On   : 26th October 2021
     * ADO ticket	: 7281
	------------------------------------------------------------*/
    @isTest
    public static void testUserInsersion(){
                
        User adminUser = [SELECT Id, UserRoleID FROM User WHERE userName='sltestuser@example.com' LIMIT 1];

        
        test.startTest();
       
        System.runAs(adminUser) {
            Account objAccount = new Account();
        objAccount.Name='Test Account' ;
        insert objAccount;
        
        Contact objContact = new Contact();
        objContact.FirstName='Test';
        objContact.LastName='SL Last Test';
        objContact.Accountid= objAccount.id;
        insert objContact;
            
           
            User objUser = new User();
            objUser.ProfileId = [SELECT Id FROM Profile WHERE Name = 'Broker Portal User'].Id;
            objUser.LastName = 'SL Test User';
            objUser.Email = 'puser000@amamama.com';
            objUser.Username = 'puser000@amamama.com' + System.currentTimeMillis();
            objUser.CompanyName = 'TEST';
            objUser.Title = 'title';
            objUser.Alias = 'alias';
            objUser.TimeZoneSidKey = 'America/Los_Angeles';
            objUser.EmailEncodingKey = 'UTF-8';
            objUser.LanguageLocaleKey = 'en_US';
            objUser.LocaleSidKey = 'en_US';
            objUser.ContactId = objContact.Id;
            insert objUser;  
            
            test.stopTest();
            
            Contact objContactRetrieved = [SELECT Id, vlocity_ins__UserId__c FROM Contact WHERE LastName = 'SL Last Test' Limit 1];
            System.assertEquals(objContactRetrieved.vlocity_ins__UserId__c,objUser.Id);
            
            objUser.isActive = false;
            update objUser;
        }  
    }
}