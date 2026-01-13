trigger MHP_EventTrigger on Event (after update, before insert) {
    
    //Updates the related Lead
    if(trigger.isUpdate){
        MHP_ActivityTriggersHandler.updateleadEvent(trigger.new);
        
    //Cheks Duplicate Initial "Outreach Appointment" Event    
    }else If(trigger.isInsert){
        MHP_ActivityTriggersHandler.existingEvent(trigger.new);
    }
}