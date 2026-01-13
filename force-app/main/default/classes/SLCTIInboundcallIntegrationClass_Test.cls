@isTest 
public class SLCTIInboundcallIntegrationClass_Test 
{
 static testMethod void testMethod1() 
 {
 Account testAccount = new Account();
 testAccount.Name='Test Account record' ;
 insert testAccount;
 
 Test.StartTest(); 

  PageReference pageRef = Page.SL_CTIInboundCallIntegration; // Adding VF page Name here
  pageRef.getParameters().put('id', String.valueOf(testAccount.Id));
  Test.setCurrentPage(pageRef);
  
  SLCTIInboundcallIntegrationClass testAccPlan = new SLCTIInboundcallIntegrationClass();
  testAccPlan.callSearchOS(); //calling the function here
  
 Test.StopTest();
 }
}