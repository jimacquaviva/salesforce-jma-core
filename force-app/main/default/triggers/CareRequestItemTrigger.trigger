trigger CareRequestItemTrigger on CareRequestItem (after insert) {   
   CareRequestItemDomain.onAfterInsert(Trigger.new);
}