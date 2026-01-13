@isTest
public class MHPContentVersionTest {
    @isTest
    public static void uploadTest(){ 
        Test.startTest();   		
        Blob bodyBlob;
        ContentVersion content = new ContentVersion();
        content.Title='Sample Doc';
        content.PathOnClient='/' + content.Title + '.jpg';
        bodyBlob = Blob.valueOf('Content Version Document');
        content.VersionData=bodyBlob; 
        content.origin = 'H';
        insert content; 
        Test.stopTest();
    }
}