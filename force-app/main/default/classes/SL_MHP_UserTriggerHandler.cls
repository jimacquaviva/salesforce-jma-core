public with sharing class SL_MHP_UserTriggerHandler {
    public static void afterinsert(List<sObject> listNewUsers){
        listNewUsers = (List<User>) listNewUsers;
        updateUserRelatedContact(listNewUsers);    
    }
    
    
    private static void updateUserRelatedContact(List<User> listNewUsers){
              
        List<Contact> listContact = new List<Contact>();
        
        for(User objUser: listNewUsers){
            if(objUser.ContactId != null){
              	listContact.add(new Contact(Id= objUser.ContactId,vlocity_ins__UserId__c= objUser.Id));
            }
        }
        updateContact(JSON.serialize(listContact));    
    }
    
    @future
    public static void updateContact(String listContact){
        
        update (List<Contact>) JSON.deserialize(listContact, List<Contact>.class);
    }
}