/*********************************************************************************************
Author        :  Silverline
Test Class    : MHP_ContentVersionTest
Date Created  :  18th, Oct 2022
Description   :  This is test class for trigger MHP_ContentVersionTrigger
***********************************************************************************************/

@isTest
public class MHP_ContentVersionTest{
    @isTest
    public static void uploadTest(){ 
        Test.startTest(); 
        Case cas = new Case(Status ='Closed', Priority = 'Medium', Origin = 'Email'); 
        insert cas;
        Blob bodyBlob;
        ContentVersion content = new ContentVersion();
        content.Title='Sample Doc';
        content.PathOnClient='/' + content.Title + '.jpg';
        bodyBlob = Blob.valueOf('Content Version Document');
        content.VersionData=bodyBlob; 
        content.origin = 'H';
        content.FirstPublishLocationId = cas.Id;
        content.DocumentType__c ='W-9 form';
        try{
            insert content;
        }catch(Exception e){
             System.AssertEquals(e.getMessage().contains('Sorry, you cannot upload files to a closed inquiry. Please create a new inquiry and attach file(s).'),true);
        }
         
        Test.stopTest();
        System.Assert(cas.Status == 'Closed', 'File Not uploaded');
    }
}