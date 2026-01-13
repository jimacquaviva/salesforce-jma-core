/******************************************************************
Author       :  Silverline
Class Name   :  MHP_MemberRosterFunction
Date Created :  12th, Jan 2023
Description  :  Class to fetch Member Roster for Provider Portal
**********************************************************************/

global with sharing class MHP_MemberRosterFunction implements vlocity_ins.VlocityOpenInterface {
    
        public static Boolean invokeMethod(String methodName, Map < String, Object > input, Map < String, Object > outMap, Map < String, Object > options) {
    
        //checking the method name passed from IP
        if(methodName.equals('getMemberRoster')) {
         getMemberRoster(input, outMap, options);
            
        }
        return true;
    }
    
    public static void getMemberRoster(Map<String,Object> inputMap, Map<String,Object> outMap, Map<String,Object> options) {
        
        String userAccountId = (String)inputMap.get('userAccountId');   
        String asOfDate = (String)inputMap.get('asOfDate');
        String pastDate = (String)inputMap.get('pastNinetyDate');
        
        Date todayDate = Date.parse(asOfDate);
        Date pastNinetyDate = Date.parse(pastDate);
        Datetime tempExpDate;
        Datetime temppcpEffDate;
        Datetime tempRecertDate; 
        Datetime tempEffDate;

        Decimal recordCount = (Decimal)inputMap.get('recordCount');
        
        Integer recordLimit = Integer.valueof(recordCount);
        
        Set<Id> setPersonAccountId = new Set<Id>();
        List<InsurancePolicyParticipantWrapper>lstWrapper = new List<InsurancePolicyParticipantWrapper>();
        Map<String,HealthcarePractitionerFacility> mapHealthCareFacility = new Map<String,HealthcarePractitionerFacility>();
        
        InsurancePolicyParticipantWrapper wrp;
        
        for(Account acc : [select PersonContactId from Account where Id =:userAccountId]){
            setPersonAccountId.add(acc.PersonContactId);
        }
        
        for(HealthcarePractitionerFacility objHPF :[ SELECT id,porg__c,practitionerid,account.parent.name,account.name FROM HealthcarePractitionerFacility 
                                                           Where  practitionerid =: setPersonAccountId AND IsActive = true]){
                                                      
            mapHealthCareFacility.put(objHPF.porg__c,objHPF );            
                                                               
        }
        List<AggregateResult> memberRecordCount = [SELECT count(id)
                            FROM InsurancePolicyParticipant
                            WHERE
                            (EffectiveDate <= :todayDate AND ExpirationDate >= :todayDate AND InsurancePolicy.isPolicyActive__c = true AND isParticipantActive__c = true AND PrimaryParticipantAccount.PrimaryCareProvider__pc =:userAccountId)
                            OR (EffectiveDate <= :todayDate AND ExpirationDate = null AND InsurancePolicy.isPolicyActive__c = true AND isParticipantActive__c = true AND PrimaryParticipantAccount.PrimaryCareProvider__pc =:userAccountId)
                            OR (ExpirationDate <= :todayDate AND ExpirationDate >= :pastNinetyDate AND isParticipantActive__c = false AND PrimaryParticipantAccount.PrimaryCareProvider__pc =:userAccountId)
                            ];  
                            Object counter = memberRecordCount[0].get('expr0');
                            system.debug('++++++++++Size'+memberRecordCount);
                            system.debug('++++++++++recordLimit'+recordLimit);
         
          system.debug('++++++++++counter'+Integer.valueOf(counter));
          if(Integer.valueOf(counter) < 2 || recordLimit == 50){
                          system.debug('++++++++++insideIf');
        for(InsurancePolicyParticipant participants:[   SELECT id,effectivedate,insurancepolicy.ispolicyactive__c,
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
                            LIMIT :recordLimit]) {
                          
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
        }else {
             MHP_MemberRosterBatch batch = new MHP_MemberRosterBatch(userAccountId,todayDate,pastNinetyDate,mapHealthCareFacility);
             Id batchJobId = Database.executeBatch(batch,200);
        
        }

        outMap.put('values',JSON.deserializeUntyped(JSON.serialize(removeDuplicate(lstWrapper))));
        outMap.put('counter', Integer.valueOf(counter));
       
   
    }

    private static List<InsurancePolicyParticipantWrapper> removeDuplicate(List<InsurancePolicyParticipantWrapper> listAllWrapperRecords){
            
        Map<Id,InsurancePolicyParticipantWrapper> mapuniqueRecords = new Map<Id,InsurancePolicyParticipantWrapper>();
        
        for(InsurancePolicyParticipantWrapper objWrap : listAllWrapperRecords){
            
            if(!mapuniqueRecords.containsKey(objWrap.accountId))
                mapuniqueRecords.put(objWrap.accountId, objWrap);
        }
        
        return mapuniqueRecords.values();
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