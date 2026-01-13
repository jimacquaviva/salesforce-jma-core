@isTest(SeeAllData=true)
private class TestSharingRule {
   public static testMethod void testRunAs() {
       //Member user
       User userMember = [SELECT Id FROM User WHERE Id = '0052g0000035ChaAAE'];
       
       //Check if the Member can access the provider. 
       System.runAs(userMember) {
            //fetch a Provider
           System.debug('==check access to provider===' +[SELECT Id FROM Account WHERE Id = '0012g00000hbRjNAAU']);       
        }
    }
    
    /*public static testMethod void testRunAs2() {
        User userJeffAdams = [SELECT Id FROM User WHERE Id = '0052g000002Y2YN'];
         System.runAs(userJeffAdams) {
            Id caseRecTypeId = Schema.SObjectType.Case.getRecordTypeInfosByName().get('General Provider Inquiry').getRecordTypeId();
            System.debug('==case record type id===' +caseRecTypeId);       
             
             Case objCase = new Case(Subject='Test Controller Acct Case', recordtypeid = caseRecTypeId);
             insert objCase;
             System.debug('==objCase===' +[select id, recordtypeid from case where id=:objCase.id]);
         }
    }*/
}