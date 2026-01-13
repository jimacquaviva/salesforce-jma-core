/*----------------------------------------------------------
 * Trigger Name : SL_MHP_UserTrigger
 * Class Name   : SL_UserTriggerHandler
 * Description  : Trigger on User object to update field
 				  vlocity_ins__UserId__c on Contact object
				  after User is saved.
 * Created By   : Pradnya Shetty
 * Created On   : 22th October 2021
 * ADO ticket	: 7281
----------------------------------------------------------*/
trigger SL_MHP_UserTrigger on User (after insert, after update) { 
    SL_Trigger.dispatchHandler(User.sObjectType,new SL_UserTriggerHandler());
}