@isTest
public class mhp_BatchAssignProviderToNonProviderTest {
    
    @testSetup
    static void testDatasetup(){        
    	
        //This will return a map containing all the recordtype developer names on the Account.
        Map<String, Schema.RecordTypeInfo> mapAccRecTypeDevNameToRecTypetInfo = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();

        Id providerRecTypeId, nonProviderRecTypeId, corporateFacilityRecTypeId, networkFacilityRecTypeId, porgFacilityRecTypeId, facilityRecTypeId, vendorAccountRecTypeId, subNetworkAccountRecTypeId;

        //Get the Record Type Id by passing the developer name.
        corporateFacilityRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('Corporate_Facility').getRecordTypeId();
        networkFacilityRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('Network_Facility').getRecordTypeId();
        subNetworkAccountRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('SubNetwork_Account').getRecordTypeId();
        vendorAccountRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('Vendor_Account').getRecordTypeId();
        porgFacilityRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('POrg_Facility').getRecordTypeId();
        facilityRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('Facility').getRecordTypeId();
        providerRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('Provider').getRecordTypeId();
        nonProviderRecTypeId = mapAccRecTypeDevNameToRecTypetInfo.get('Non_Provider').getRecordTypeId();

        
        Account objCorporate_Facility = new Account(Name = 'Corporate_Facility', RecordTypeId = corporateFacilityRecTypeId);
        insert objCorporate_Facility;

        Account objNetwork_Facility = new Account(Name = 'Network_Facility', RecordTypeId = networkFacilityRecTypeId, ParentId = objCorporate_Facility.Id);
        insert objNetwork_Facility;

        Account objSubNetwork_Account = new Account(Name = 'SubNetwork_Account', RecordTypeId = subNetworkAccountRecTypeId, ParentId = objNetwork_Facility.Id);
        insert objSubNetwork_Account;

        Account objPOrg_Account = new Account(Name = 'POrg_Account', RecordTypeId = porgFacilityRecTypeId, ParentId = objNetwork_Facility.Id);
        insert objPOrg_Account;

        Account objVendor_Account = new Account(Name = 'Vendor_Account', RecordTypeId = vendorAccountRecTypeId, ParentId = objSubNetwork_Account.Id);

        Account objFacility1 = new Account(Name = 'Facility1', RecordTypeId = facilityRecTypeId, ParentId = objPOrg_Account.Id);
        Account objFacility2 = new Account(Name = 'Facility2', RecordTypeId = facilityRecTypeId);
        Account objProvider1 = new Account(LastName = 'Provider1', RecordTypeId = providerRecTypeId);
        Account objProvider2 = new Account(LastName = 'Provider2', RecordTypeId = providerRecTypeId);
        Account objProvider3 = new Account(LastName = 'Provider3', RecordTypeId = providerRecTypeId);

        List<Account> lstAccounts = new List<Account>{ 
            objVendor_Account, objFacility1, objFacility2,objProvider1, objProvider2, objProvider3
        };
        insert lstAccounts;

        Account objNonProvider = new Account(FirstName = 'Test', LastName = 'Non_Provider', RecordTypeId = nonProviderRecTypeId, ProviderHierarchyAssignment__c = objCorporate_Facility.Id);
        insert objNonProvider;

        Profile profile = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        UserRole userrole = [Select Id, DeveloperName From UserRole WHERE ParentRoleId = NULL  Limit 1];
        User adminUser;

        System.runAs(new User(Id=UserInfo.getUserId())){
            adminUser = new User(Alias = 'sltst',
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

        Profile memberPortalProfile = [SELECT Id FROM Profile WHERE Name = 'Administrative Provider Portal User'];
        User nonProviderUser;
        System.runAs(adminUser) {
            nonProviderUser = new User(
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
                ContactId = [select personContactId from account where id=:objNonProvider.Id].personContactId);
            insert nonProviderUser;
        }

        List<Vendor_Contracted_Account__c> lsrVCA = new List<Vendor_Contracted_Account__c>{
            new Vendor_Contracted_Account__c(Vendor__c = objVendor_Account.Id, Facility_Provider__c = objFacility2.Id),
            new Vendor_Contracted_Account__c(Vendor__c = objVendor_Account.Id, Facility_Provider__c = objProvider1.Id)
        };
        insert lsrVCA;

        List<Account> lstProviders = [ SELECT PersonContactId FROM Account WHERE Name = 'Provider2' OR Name = 'Provider3'];

        List<HealthcarePractitionerFacility> lstHPF = new List<HealthcarePractitionerFacility>{
            new HealthcarePractitionerFacility(Name = 'HPF1', PractitionerId = lstProviders[0].PersonContactId, AccountId = objFacility2.Id),
            new HealthcarePractitionerFacility(Name = 'HPF2', PractitionerId = lstProviders[1].PersonContactId, AccountId = objFacility1.Id)
        };
        insert lstHPF;

        insert new AccountShare(AccountId = objProvider1.Id, 
                    UserOrGroupId = nonProviderUser.Id,
                    AccountAccessLevel = 'Edit',                                                                         
                    CaseAccessLevel = 'Edit', 
                    OpportunityAccessLevel = 'None'
                    );

        insert new AccountAssignment__c(Account__c = objNonProvider.Id, AssignedAccount__c = objProvider1.Id);
}

    @isTest
    public static void testBatchApex(){

        List<AccountAssignment__c> lstAccountAssignments = [    select id from AccountAssignment__c];
        System.assertEquals(lstAccountAssignments.size(), 1);

        Test.startTest();

        Database.executeBatch(new mhp_BatchAssignProvidersToNonProviders(), 200);

        mhp_ScheduleAssignProvidersToNonProvider testsche = new mhp_ScheduleAssignProvidersToNonProvider();
        String sch = '0 0 23 * * ?';
        system.schedule('Test status Check', sch, testsche );
        Test.stopTest();

        lstAccountAssignments = [    select id from AccountAssignment__c];
        System.assertEquals(lstAccountAssignments.size(), 3);
    }
}