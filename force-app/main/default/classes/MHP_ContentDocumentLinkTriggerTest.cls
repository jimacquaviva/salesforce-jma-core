@isTest
public class MHP_ContentDocumentLinkTriggerTest {

    @isTest
    public static void FileTest(){
        
        vlocity_ins__Application__c app = new vlocity_ins__Application__c();
        app.Name = 'Sample Application 1';
        app.vlocity_ins__Status__c = 'Pending';
        insert app;
    
        Blob bodyBlob;
        ContentVersion content = new ContentVersion();
        content.Title='Header_Picture';
        content.PathOnClient='/' + content.Title + '.jpg';
        bodyBlob = Blob.valueOf('Unit Test ContentVersion Body');
        content.VersionData=bodyBlob; 
        content.origin = 'H';
        insert content;
        
        ContentDocumentLink newFile = new ContentDocumentLink();
        newFile.LinkedEntityId = app.Id;
        //newFile.Visibility = 'AllUsers'; 
        newFile.ContentDocumentId = [select ContentDocumentId from Contentversion where id =: content.id].ContentDocumentId;
        
        insert newFile;
    }
}