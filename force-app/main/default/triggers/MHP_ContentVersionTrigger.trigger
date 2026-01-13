/*********************************************************************************************
Author        :  Silverline
trigger Name  :  MHP_ContentVersionTrigger
trigger Handler: MHP_ContentVersionTriggerHandlerClass
Date Created  :  18th, Oct 2022
Description   :  This is trigger is used to stop the user from uploading file for closed cases.
***********************************************************************************************/
trigger MHP_ContentVersionTrigger on ContentVersion (before insert) {
    
    if(Trigger.isBefore && Trigger.isInsert) {
    
        MHP_ContentVersionTriggerHandlerClass.validateContentVersionForClosedCase(trigger.new);
    }
}