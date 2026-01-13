public class MHP_ContentDocumentLinkTriggerHandler {
    
    public static void fileVisibility(List<ContentDocumentLink> files){
        
        List<ContentDocumentLink> docs = new List<ContentDocumentLink>();
        
        for(ContentDocumentLink file : files){ 
            ContentDocumentLink newFile = new ContentDocumentLink();
            newFile.ContentDocumentId = file.ContentDocumentId;
            newFile.Id = file.Id;
            newFile.Visibility = 'AllUsers';
            docs.Add(newFile);
        } 
        update docs;
    }
}