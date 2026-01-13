/******************************************************************
Author       :  Silverline
Class Name   :  MHP_MemberRosterBatch
Date Created :  7th, Feb 2023
Description  :  Class to fetch Member Roster for Provider Portal
**********************************************************************/

global class MHP_MemberRosterBatch implements Database.Batchable<sObject>,Database.Stateful {
      String userAccountId;
      Date todayDate;
      Date pastNinetyDate;
      String generatedCSVFile ='';
      Map<String,HealthcarePractitionerFacility> mapHealthCareFacility;
      List<InsurancePolicyParticipantWrapper>lstWrapper = new List<InsurancePolicyParticipantWrapper>();
       InsurancePolicyParticipantWrapper wrp;
    public MHP_MemberRosterBatch(String tempuserAccountId,Date temptodayDate, Date temppastNinetyDate,Map<String,HealthcarePractitionerFacility> tempmapHealthCareFacility ) {
       userAccountId = tempuserAccountId;
       todayDate = temptodayDate;
       pastNinetyDate = temppastNinetyDate;
       mapHealthCareFacility = tempmapHealthCareFacility;
    }
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
         system.debug('++++++++++Started');
        return Database.getQueryLocator([   SELECT id,effectivedate,insurancepolicy.ispolicyactive__c,
                                                        primaryparticipantaccount.PrimaryCareProvider__pr.PersonContactId,
                                                        primaryparticipantaccount.PrimaryCareProvider__pr.FirstName,
                                                        primaryparticipantaccount.PrimaryCareProvider__pr.LastName,
                                                        primaryparticipantaccount.PrimaryCareProvider__pr.NPI__c,
                                                        primaryparticipantaccount.PrimaryCareProvider__pr.MHPProviderID__c,expirationdate,isparticipantactive__c,
                                                        primaryparticipantaccount.primarycareprovider__pc,role,
                                                        insurancepolicy.nameinsured.name,primaryparticipantaccount.personmailingstreet,
                                                        insurancepolicy.product.benefitpackage__c,primaryparticipantaccount.personmailingcity,
                                                        primaryparticipantaccount.dateofbirth__pc,primaryparticipantaccount.firstname,
                                                        primaryparticipantaccount.lineofbusiness__c,primaryparticipantaccount.primarylanguagespoken__pc,
                                                        primaryparticipantaccount.lastname,primaryparticipantaccount.memberid__c,
                                                        primaryparticipantaccount.pcpeffectivedate__pc,primaryparticipantaccount.pcporg__c,
                                                        primaryparticipantaccount.personhomephone,primaryparticipantaccount.dateofrecertification__c,
                                                        primaryparticipantaccount.HealthCloudGA__Gender__pc,primaryparticipantaccount.personmailingstate,
                                                        primaryparticipantaccount.vlocity_ins__status__pc,insurancepolicy.product.groupnum__c,
                                                        primaryparticipantaccount.personmailingpostalcode,primaryparticipantaccountid 
                                                        FROM InsurancePolicyParticipant 
                                                        WHERE 
                            (EffectiveDate <= :todayDate AND ExpirationDate >= :todayDate AND InsurancePolicy.isPolicyActive__c = true AND isParticipantActive__c = true AND PrimaryParticipantAccount.PrimaryCareProvider__pc =:userAccountId) 
                            OR (EffectiveDate <= :todayDate AND ExpirationDate = null AND InsurancePolicy.isPolicyActive__c = true AND isParticipantActive__c = true AND PrimaryParticipantAccount.PrimaryCareProvider__pc =:userAccountId) 
                            OR (ExpirationDate <= :todayDate AND ExpirationDate >= :pastNinetyDate AND isParticipantActive__c = false AND PrimaryParticipantAccount.PrimaryCareProvider__pc =:userAccountId)
                            ]);
    }
    
    global void execute(Database.BatchableContext BC, List<InsurancePolicyParticipant> lstInsurancePolicyParticipant) {
        Datetime tempExpDate;
        Datetime temppcpEffDate;
        Datetime tempRecertDate; 
        Datetime tempEffDate;
        system.debug('++++++++++Execute'+lstInsurancePolicyParticipant);
        for (InsurancePolicyParticipant participants : lstInsurancePolicyParticipant) {
              wrp = new InsurancePolicyParticipantWrapper();
            tempExpDate = temppcpEffDate = tempRecertDate = tempEffDate = null;
                      
            if(!mapHealthCareFacility.isEmpty() && mapHealthCareFacility.containsKey(participants.primaryparticipantaccount.pcporg__c)){

                wrp.PorgName = mapHealthCareFacility.get(participants.primaryparticipantaccount.pcporg__c).Account.Name;
                wrp.NetOrg   = mapHealthCareFacility.get(participants.primaryparticipantaccount.pcporg__c).Account.Parent.Name;
            }

            if(participants.EffectiveDate != null){

                tempEffDate = (participants.EffectiveDate).date();
                wrp.EnrEffDate =  tempEffDate.format('MM/dd/yyyy');
            }

            if(participants.ExpirationDate != null){

                tempExpDate = (participants.ExpirationDate).date();
                wrp.EnrExpDate =  tempExpDate.format('MM/dd/yyyy');
            }

            if(participants.PrimaryParticipantAccount.DateOfRecertification__c != null ){

                tempRecertDate = participants.PrimaryParticipantAccount.DateOfRecertification__c;
                wrp.RecertDate =  tempRecertDate.format('MM/dd/yyyy');
            }

            if(participants.PrimaryParticipantAccount.PCPEffectiveDate__pc != null){

                temppcpEffDate = participants.PrimaryParticipantAccount.PCPEffectiveDate__pc;
                wrp.PCPEffDate =  temppcpEffDate.format('MM/dd/yyyy');
            }

            if(participants.Role!= null && participants.Role!='Subscriber'){
                wrp.HOHName =  participants.insurancepolicy.nameinsured.name;
            }

            wrp.Status = participants.PrimaryParticipantAccount.vlocity_ins__Status__pc;
            wrp.Phone = participants.PrimaryParticipantAccount.PersonHomePhone;
            wrp.BenPkg = participants.InsurancePolicy.Product.BenefitPackage__c;
            wrp.Tier = participants.InsurancePolicy.Product.GroupNum__c;
            wrp.PCPFirstName = participants.PrimaryParticipantAccount.PrimaryCareProvider__pr.FirstName;
            wrp.PCPLastName = participants.PrimaryParticipantAccount.PrimaryCareProvider__pr.LastName;
            wrp.NPI = participants.PrimaryParticipantAccount.PrimaryCareProvider__pr.NPI__c;
            wrp.PCP = participants.PrimaryParticipantAccount.PrimaryCareProvider__pr.MHPProviderID__c;
            wrp.DOB = participants.PrimaryParticipantAccount.DateOfBirth__pc;
            wrp.FirstName = participants.PrimaryParticipantAccount.FirstName;
            wrp.accountId = participants.primaryparticipantaccountid;
            wrp.LastName = participants.PrimaryParticipantAccount.LastName;
            wrp.LOB = participants.PrimaryParticipantAccount.LineOfBusiness__c;
            wrp.PCPOrg = participants.PrimaryParticipantAccount.PCPOrg__c;
            wrp.MemberNum = participants.PrimaryParticipantAccount.MemberID__c;
            wrp.Sex = participants.PrimaryParticipantAccount.HealthCloudGA__Gender__pc;
            wrp.City =participants.PrimaryParticipantAccount.PersonMailingCity;
            wrp.Zip = participants.PrimaryParticipantAccount.PersonMailingPostalCode;
            wrp.State= participants.PrimaryParticipantAccount.PersonMailingState;
            wrp.Address1 = participants.PrimaryParticipantAccount.PersonMailingStreet;
            wrp.Lang = participants.PrimaryParticipantAccount.PrimaryLanguageSpoken__pc;
                
            lstWrapper.add(wrp);
            
        }
           system.debug('++++++++++lstWrapper'+lstWrapper);    
       system.debug('++++++++++begin generatedCSVFile'+generatedCSVFile);
        
        List<String> csvRowValues = new List<String>();
        for(InsurancePolicyParticipantWrapper roster:lstWrapper){
            
            String fileRow = roster.PCPFirstName.split(',')
                            +','+ roster.PCPLastName
                            +','+ roster.PorgName
                            +','+ roster.NetOrg
                            +','+ roster.EnrEffDate 
                            +','+ roster.EnrExpDate
                            +','+ roster.RecertDate
                            +','+ roster.PCPEffDate
                            +','+ roster.HOHName
                            +','+ roster.Status
                            +','+ roster.Phone
                            +','+ roster.BenPkg
                            +','+ roster.Tier
                            +','+ roster.NPI
                            +','+ roster.PCP
                            +','+ roster.DOB
                            +','+ roster.FirstName
                            +','+ roster.LastName
                            +','+ roster.LOB
                            +','+ roster.PCPOrg
                            +','+ roster.MemberNum
                            +','+ roster.Sex
                            +','+ roster.City
                            +','+ roster.Zip
                            +','+ roster.State
                            +','+ roster.Address1
                            +','+ roster.Lang
                            +','+ roster.accountId;
            csvRowValues.add(fileRow);
        }
        
        generatedCSVFile = String.join(csvRowValues,'\n');
        system.debug('++++++++++end generatedCSVFile'+generatedCSVFile);   
         
        }
    
    global void finish(Database.BatchableContext BC) {
       // String emailAddress = UserInfo.getUserEmail();
        system.debug('++++++++++ final generatedCSVFile'+generatedCSVFile);  
        String queryFields = 'PCPFirstName,PCPLastName,PorgName,NetOrg,EnrEffDate,EnrExpDate,RecertDate,PCPEffDate,HOHName,Status,Phone,BenPkg,Tier,NPI,PCP,DOB,FirstName,LastName,LOB,PCPOrg,MemberNum,Sex,City,Zip,State,Address1,Lang,accountId';
        String csvFile = queryFields + '\n' +generatedCSVFile;
        
        Messaging.EmailFileAttachment csvAttachment = new Messaging.EmailFileAttachment();
        Blob csvBlob = blob.valueOf(csvFile);
        String csvName = 'MemberRoster.csv';
        csvAttachment.setFileName(csvName);
        csvAttachment.setBody(csvBlob);
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        //String[] toAddresses = new String[]{emailAddress};
        String[] toAddresses = new String[]{'Puja.Kumari@silverlinecrm.com'};
        String subject = 'Member Roster downloaded';
        email.setSubject(subject);
        email.setToAddresses(toAddresses);
        email.setPlainTextBody('Member Roster');
        email.setFileAttachments(new Messaging.EmailFileAttachment[]{csvAttachment});
        Messaging.SendEmailResult[] r = Messaging.sendEmail(new Messaging.SingleEmailMessage[]{email});  
    }
       //wrapper class
    @TestVisible
    public class InsurancePolicyParticipantWrapper{
    
        public String PorgName;
        Public String accountId;
        public String NetOrg;
        Public String EnrEffDate;
        Public String EnrExpDate;
        public String Status;
        public String Phone;
        public String BenPkg;
        public String Tier;
        public String PCPFirstName;
        public String PCPLastName;
        public String NPI;
        public String PCP;
        public Date DOB;
        public String FirstName;
        public String LastName;
        public String LOB;
        public String MemberNum;
        public String PCPEffDate;
        public String PCPOrg;
        public String Address1;
        public String City;
        public String Zip;
        public String Lang;
        public String Sex;
        public String RecertDate;
        public String State;
        public String HOHName;
    } 
}