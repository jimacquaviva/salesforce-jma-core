public class MHP_ActivityTriggersHandler {
    
    // 1- Create lead Events
    public static void createLeadEvent(List<Lead> leads){
        
        List<Event> eventList = new List<Event>(); 
        
        for(Lead newLead : leads){
            if(newLead.Scheduled_Appointment_Date_Time__c != null){
                eventList.add(new Event(WhoId = newLead.Id, StartDateTime = newLead.Scheduled_Appointment_Date_Time__c, DurationInMinutes = 60, 
                                        OwnerId = newLead.OwnerId, Subject = 'Initial Outreach Appointment', Type = 'Meeting'));
            }
        }
        if(eventList.size() > 0){
            insert eventList;
        }
    }
    
    
    // 2- Evaluates Existing Events
    public static void existingEvent(List<Event> events){
        
        Set<Id> whoIds = new Set<Id>();
        
        For(Event newEvent : events){
            if(newEvent.WhoId!=null && newEvent.WhoId.getSObjectType().getDescribe().getName() == 'Lead'){
                whoIds.add(newEvent.WhoId);
            }
        }  
        List<Event> eventList = [Select Id, Subject from Event Where WhoId IN:whoIds];
        
        For(Event newEvent : events){
            for(Event evt : eventList){
                if(evt.Subject == 'Initial Outreach Appointment' && newEvent.Subject == 'Initial Outreach Appointment'){
                    newEvent.addError('Duplicate Event with subject "Initial Outreach Appointment"');
                }
            }
        }
    }
    
    
    
    // 3- Update lead Events
    public static void updateleadEvent(List<Event> events){
        
        Set<Id> whoIds = new Set<Id>();
        
        For(Event newEvent : events){
            if(newEvent.WhoId!=null && newEvent.WhoId.getSObjectType().getDescribe().getName() == 'Lead'){
                whoIds.add(newEvent.WhoId);
            }
        }
        List<Lead> leads = [select Id, Scheduled_Appointment_Date_Time__c from Lead where Id IN :whoIds];
        
        //updating the Scheduled_Appointment_Date_Time__c on Leads
        Map<Id, Lead> uniqueLeads = new Map<Id, Lead>();
        for(Event newEvent : events){     
            for(Lead ld : leads){
                if(newEvent.Subject == 'Initial Outreach Appointment' && ld.Id == newEvent.WhoId && newEvent.StartDateTime >= DateTime.now() && newEvent.StartDateTime <> ld.Scheduled_Appointment_Date_Time__c){    
                    if(uniqueLeads.get(newEvent.WhoId) != null){
                        Lead readyLead = uniqueLeads.get(newEvent.WhoId);
                        if(readyLead.Scheduled_Appointment_Date_Time__c < newEvent.StartDateTime){
                            readyLead.Scheduled_Appointment_Date_Time__c = newEvent.StartDateTime;
                            uniqueLeads.put(newEvent.WhoId,readyLead);
                        }
                    }else{
                        ld.Scheduled_Appointment_Date_Time__c = newEvent.StartDateTime;
                        uniqueLeads.put(newEvent.WhoId,ld);
                    }
                }
            }
        }
        List<Lead> leadUpdateList = uniqueLeads.values();
        if(leadUpdateList != null){
            update leadUpdateList;
        }
    }  
    
    
    // 4- Update Task Events
    public static void updateLeadOnTask(List<Task> tasks){
        
        Set<Id> whoIds = new Set<Id>();
        
        For(Task newTask : tasks){ 
            if(newTask.WhoId!=null && newTask.WhoId.getSObjectType().getDescribe().getName() == 'Lead'){
                whoIds.add(newTask.WhoId);
            }
        }
        List<Lead> leadList = [select Id, LastCommunicationDate__c, CommunicationStatus__c, Status from Lead where Id IN: whoIds]; 
        
        //updating fields on Leads
        Map<Id, Lead> uniqueLeads = new Map<Id, Lead>();
        
        for(Task task : tasks ){
            for(Lead ld : leadList){
                //updating communication Date field
                if(ld.Id == task.WhoId && task.Subject != null && task.Subject == 'Call' && task.ActivityDate >= Date.today()){
                    if(uniqueLeads.get(task.WhoId) != null){
                        Lead readyLead = uniqueLeads.get(task.WhoId);
                        if(readyLead.LastCommunicationDate__c < task.ActivityDate){
                            ld.LastCommunicationDate__c = task.ActivityDate;
                            uniqueLeads.put(task.WhoId,ld);
                        }
                    }else{
                        ld.LastCommunicationDate__c = task.ActivityDate;
                        uniqueLeads.put(task.WhoId,ld);
                    }
                }
                
                //Updating lead Status fields.
                if(task.CommunicationOutcomeReason__c == 'Application Completed' || task.CommunicationOutcomeReason__c == 'Applying for Medicare on-line' || task.CommunicationOutcomeReason__c =='Applying for Medicare via phone' ||
                   task.CommunicationOutcomeReason__c == 'Assisted with Enrollment Application' || task.CommunicationOutcomeReason__c == 'Enrolled with other MetroPlus MFE'||
                   task.CommunicationOutcomeReason__c == 'Has Active Coverage with MetroPlus' || task.CommunicationOutcomeReason__c == 'Medicare Application Print-Out received'||
                   task.CommunicationOutcomeReason__c == 'Enrolled with on-exchange with other MFE' || task.CommunicationOutcomeReason__c == 'Language Barrier'){
                       ld.Status = 'Completed';
                       
                   }else if(task.CommunicationOutcomeReason__c == 'Appointment Created' || task.CommunicationOutcomeReason__c == 'Deceased' || 
                            task.CommunicationOutcomeReason__c == 'Follow up Needed' || task.CommunicationOutcomeReason__c == 'Going to Social Security in person to apply'||
                            task.CommunicationOutcomeReason__c == 'Incomplete - Missing Information' || task.CommunicationOutcomeReason__c == 'Language Barrier'||
                            task.CommunicationOutcomeReason__c == 'Lead Moved' || task.CommunicationOutcomeReason__c == 'Lives in a Shelter' || 
                            task.CommunicationOutcomeReason__c == 'Over Age 64' || task.CommunicationOutcomeReason__c == 'Requested Call Back Later' || 
                            task.CommunicationOutcomeReason__c == 'Bad E-Mail Address' || task.CommunicationOutcomeReason__c == 'Email Sent' ||
                            task.CommunicationOutcomeReason__c == 'Hung Up' || task.CommunicationOutcomeReason__c == 'Left Message on Answering Machine'||
                            task.CommunicationOutcomeReason__c == 'Left Message w/Family Member' || task.CommunicationOutcomeReason__c == 'Letter Sent'||
                            task.CommunicationOutcomeReason__c == 'Other'|| task.CommunicationOutcomeReason__c == 'Visit No-Show' || task.CommunicationOutcomeReason__c == 'Text Message Sent'||
                            task.CommunicationOutcomeReason__c == 'No Answer'){
                                ld.Status = 'Open';
                                
                            }else if(task.CommunicationOutcomeReason__c == 'Deceased' || task.CommunicationOutcomeReason__c == 'Disenrollment Lead is enrolled with other LOB'||
                                     task.CommunicationOutcomeReason__c == 'Disenrollment Lead is reinstated' || task.CommunicationOutcomeReason__c == 'Duplicate Lead' ||
                                     task.CommunicationOutcomeReason__c == 'Enrolled - Dependent(s) Only' || task.CommunicationOutcomeReason__c == 'Enrolled - Employee'||
                                     task.CommunicationOutcomeReason__c == 'Enrolled - Employee + Dependent(s)' || task.CommunicationOutcomeReason__c == 'Enrolled in Other Plan'||
                                     task.CommunicationOutcomeReason__c == 'Enrolled In Other Plan - Dependent(s) Only' || task.CommunicationOutcomeReason__c == 'Enrolled In Other Plan - Employee'||
                                     task.CommunicationOutcomeReason__c == 'Enrolled In Other Plan - Employee + Dependent(s)' || task.CommunicationOutcomeReason__c == 'Has Active Coverage with another plan'||
                                     task.CommunicationOutcomeReason__c == 'Has Active Coverage with HRA' || task.CommunicationOutcomeReason__c == 'Has Other Insurance'||
                                     task.CommunicationOutcomeReason__c == 'Immigration Status Ineligible' || task.CommunicationOutcomeReason__c == 'Income Too High' ||
                                     task.CommunicationOutcomeReason__c == 'Letter Sent - 3 Attempts' || task.CommunicationOutcomeReason__c == 'LetterSent - No Phone' ||
                                     task.CommunicationOutcomeReason__c == 'Lives Outside Service Area' || task.CommunicationOutcomeReason__c == 'Moved out of service area' ||
                                     task.CommunicationOutcomeReason__c == 'No longer Interested' || task.CommunicationOutcomeReason__c == 'Not Eligible' || task.CommunicationOutcomeReason__c == 'Not Interested' ||
                                     task.CommunicationOutcomeReason__c == 'Over 65 (referred to Medicare or HRA)' || task.CommunicationOutcomeReason__c == 'No Response - 3 Attempts' ||
                                     task.CommunicationOutcomeReason__c == 'Phone Disconnected' || task.CommunicationOutcomeReason__c == 'Time Lapse - Automated Process' || 
                                     task.CommunicationOutcomeReason__c == 'Unable to Reach' || task.CommunicationOutcomeReason__c == 'Wrong Phone Number'){
                                         ld.Status = 'Closed';
                                     }
                uniqueLeads.put(task.WhoId,ld);
            }
        }
        if(!uniqueLeads.values().isEmpty()){
            update uniqueLeads.values();
        }
    }
}