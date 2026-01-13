public with sharing class mhp_ScheduleAssignProvidersToNonProvider implements Schedulable {

    public void execute(SchedulableContext SC) {
    
        mhp_BatchAssignProvidersToNonProviders batchClass = new mhp_BatchAssignProvidersToNonProviders(); 
        database.executeBatch(batchClass, 50);
    }
}