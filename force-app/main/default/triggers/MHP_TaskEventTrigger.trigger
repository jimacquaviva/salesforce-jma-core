trigger MHP_TaskEventTrigger on Task (After insert) {
    
    if(trigger.isAfter){
        MHP_ActivityTriggersHandler.updateLeadOnTask(trigger.new);
    }
}