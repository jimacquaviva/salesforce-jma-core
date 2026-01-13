trigger MHP_FilesTrigger on ContentDocumentLink (After insert) {
    
    if(trigger.isAfter){
        MHP_ContentDocumentLinkTriggerHandler.fileVisibility(trigger.new);
    }
    
}