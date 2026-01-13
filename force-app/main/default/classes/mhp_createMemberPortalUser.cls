/**********************************************************************
Author       :  Silverline
Class Name   :  mhp_createMemberPortalUser
Date Created :  10th, Oct 2022
Description  :  Class to Craeate External User during Registration process.
                This class is called from OS mhp_mpregistrationform_english.
                Parameter passed = FirstName, LastName, UserName, Email, Password, AccountId, ContactId
**********************************************************************/
global with sharing class mhp_createMemberPortalUser implements vlocity_ins.VlocityOpenInterface {
   
    //Method that is used when calling apex class from Integration procedure
    public Boolean invokeMethod(String methodName, Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
    
        if (methodName.equals('createUser')) {
            createUser(input, outMap, options);
        }
        return true;
    }

    public void createUser(Map<String, Object> input, Map<String, Object> outMap, Map<String, Object> options) {
    
        try {  
                                                        
            String firstName = (String)input.get('FirstName');
            String lastName = (String)input.get('LastName');
            String userName = (String)input.get('UserName');
            Integer firstNameEndIndex;
            
            if(firstName.length() > 7)
            {
                firstNameEndIndex = 7;
            }else{
                firstNameEndIndex = firstName.length();
            }  
                                                           
            User u = new user();
            u.FirstName = (String)input.get('FirstName');
            u.LastName = (String)input.get('LastName');
            u.Email = (String)input.get('Email');
            u.CommunityNickname = userName.substring(0,userName.indexOfAny('@')) + string.valueOf(math.random()).substring(0,6); //Unique Name
            u.Alias =  lastName.substring(0,1) + firstName.substring(0,firstNameEndIndex); // only 8 characters
            u.Username = (String)input.get('UserName'); 
            u.LocaleSidKey = 'en_US';
            u.TimeZoneSidKey = 'America/New_York';
            u.LanguageLocaleKey = 'en_US';
            u.EmailEncodingKey = 'ISO-8859-1';
            u.ContactId = (String)input.get('ContactId');
            u.MobilePhone = (String)input.get('MobileNumber');
            u.IsActive = true;
            //Site method that Creates User                                                       
            String userId = Site.createExternalUser(u, (String)input.get('AccountId'), (String)input.get('Password'));
            outMap.put('isUserCreated',true);  
                       
        } catch(Site.ExternalUserCreateException ex) {          
            outMap.put('isUserCreated',false);  
            outMap.put('errorMessage',ex.getMessage());    
        }
    }
}