/**********************************************************************
Author       :  Silverline
Class Name   :  mhp_ScheduleUpdateRxCarrierOnUserMP
Date Created :  17th, Oct 2022
Description  :  Class to Schedule mhp_BatchUpdateCurrentRxCarrierOnUserMP Class
**********************************************************************/
global class mhp_ScheduleUpdateRxCarrierOnUserMP implements Schedulable {

    global void execute(SchedulableContext SC) {
    
        mhp_BatchUpdateCurrentRxCarrierOnUserMP batchClass = new mhp_BatchUpdateCurrentRxCarrierOnUserMP(); 
        database.executeBatch(batchClass);
    }
}