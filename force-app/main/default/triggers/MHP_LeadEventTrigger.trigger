trigger MHP_LeadEventTrigger on Lead (after insert) {

    if(trigger.isAfter){
        MHP_ActivityTriggersHandler.createLeadEvent(trigger.new);
    }
}