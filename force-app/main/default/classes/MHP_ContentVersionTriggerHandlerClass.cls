/*********************************************************************************************
Author        :  Silverline
trigger Handler: MHP_ContentVersionTriggerHandlerClass
Date Created  :  18th, Oct 2022
Description   :  This is trigger handler class.
***********************************************************************************************/
public class MHP_ContentVersionTriggerHandlerClass {

    public static void validateContentVersionForClosedCase(List<ContentVersion> newContentVersion){
    
        /**Stop the user from uploading file for closed cases**/
        String profileName = [  SELECT Name 
                                FROM Profile 
                                WHERE Id = :UserInfo.getProfileId()
                            ].Name;
       
        if(profileName == 'Member Portal User' || profileName == 'Provider Portal User' || Test.isRunningTest()) {
            
            Set<Id> setCaseIds = new Set<Id>();
            Set<Id> setClosedCaseIds = new Set<Id>();
        
            for(ContentVersion a: newContentVersion) {
            
                if(a.FirstPublishLocationId != null && a.FirstPublishLocationId.getSobjectType().getDescribe().getName() == 'Case') {
                    setCaseIds.add(a.FirstPublishLocationId);
                }
            }
            
            if(!setCaseIds.isEmpty()) {
            
                for(Case c : [    SELECT Id 
                                  FROM Case 
                                  WHERE Status = 'Closed' 
                                  AND Id IN :setCaseIds
                             ]) {
                             
                    setClosedCaseIds.add(c.Id);
                }
                
                if(!setClosedCaseIds.isEmpty()) {
                
                    for(ContentVersion a: newContentVersion) {
                    
                        if(a.FirstPublishLocationId != null && 
                            a.FirstPublishLocationId.getSobjectType().getDescribe().getName() == 'Case' && 
                            setClosedCaseIds.contains(a.FirstPublishLocationId)) {
                                a.addError('Sorry, you cannot upload files to a closed inquiry. Please create a new inquiry and attach file(s).');
                        }
                        
                    }
                }
            }
        }
    }
}