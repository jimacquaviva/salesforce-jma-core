@isTest
public class MHP_ActivityTriggersTest {
    
    @isTest
    public static void activityTest(){       
        
        Test.startTest();
        
        //Creating Leads
        String firstName ='Lead';
        String lastName ='LastName';
        
        List<Lead> leadList = New List<Lead>();
        for(Integer i=0; i<70; i++){
            leadList.add(new Lead(OwnerId=UserInfo.getUserId(), Salutation='Mr.', FirstName = firstName+i, LastName = lastName+i, Status = 'Completed', Scheduled_Appointment_Date_Time__c=DateTime.now()+5));
        }
        insert leadList;
        
        
        //Creating Events.
        List<Event> event = new List<Event>();
        event.add(New Event(OwnerId = leadList[0].OwnerId, WhoId=leadList[0].Id, Subject='Other', StartDateTime=DateTime.now(), EndDateTime=DateTime.now()));
        insert event;
        
        //Updating Events.
        List<Event> updatEvent = new List<Event>();
        updatEvent.add(New Event(Id =event[0].Id, OwnerId = event[0].OwnerId, WhoId=event[0].WhoId, Subject='Other', StartDateTime=DateTime.now()-2, EndDateTime=DateTime.now()));
        update updatEvent;
        
        
        //Preparing values for picklist on tasks
        List<String> communicationOR = new List<String>();
        communicationOR.add('Application Completed');
        communicationOR.add('Applying for Medicare on-line');
        communicationOR.add('Applying for Medicare via phone');
        communicationOR.add('Appointment Created');
        communicationOR.add('Assisted with Enrollment Application');
        communicationOR.add('Bad E-Mail Address');
        communicationOR.add('Deceased');
        communicationOR.add('Disenrollment Lead is enrolled with other LOB');
        communicationOR.add('Disenrollment Lead is reinstated');
        communicationOR.add('Duplicate Lead');
        communicationOR.add('Email Sent');
        communicationOR.add('Enrolled - Dependent(s) Only');
        communicationOR.add('Enrolled - Employee');
        communicationOR.add('Enrolled - Employee + Dependent(s)');
        communicationOR.add('Enrolled in Other Plan');
        communicationOR.add('Enrolled In Other Plan - Dependent(s) Only');
        communicationOR.add('Enrolled In Other Plan - Employee');
        communicationOR.add('Enrolled In Other Plan - Employee + Dependent(s)');
        communicationOR.add('Enrolled with on-exchange with other MFE');
        communicationOR.add('Enrolled with other MetroPlus MFE');
        communicationOR.add('Follow up Needed');
        communicationOR.add('Going to Social Security in person to apply');
        communicationOR.add('Has Active Coverage with another plan');
        communicationOR.add('Has Active Coverage with HRA');
        communicationOR.add('Has Active Coverage with MetroPlus');
        communicationOR.add('Has Other Insurance');
        communicationOR.add('Hung Up');
        communicationOR.add('Immigration Status Ineligible');
        communicationOR.add('Income Too High');
        communicationOR.add('Incomplete - Missing Information');
        communicationOR.add('Language Barrier');
        communicationOR.add('Lead Moved');
        communicationOR.add('Left Message on Answering Machine');
        communicationOR.add('Left Message w/Family Member');
        communicationOR.add('Letter Sent');
        communicationOR.add('Letter Sent - 3 Attempts');
        communicationOR.add('LetterSent - No Phone');
        communicationOR.add('Lives in a Shelter');
        communicationOR.add('Lives Outside Service Area');
        communicationOR.add('Medicare Application Print-Out received');
        communicationOR.add('Missing Contact Information');
        communicationOR.add('Moved out of service area');
        communicationOR.add('No Answer');
        communicationOR.add('No longer Interested');
        communicationOR.add('No Response - 3 Attempts');
        communicationOR.add('Not Eligible');
        communicationOR.add('Not Interested');
        communicationOR.add('Other');
        communicationOR.add('Over 65 (referred to Medicare or HRA)');
        communicationOR.add('Over Age 64');
        communicationOR.add('Phone Disconnected');
        communicationOR.add('Requested Call Back Later');
        communicationOR.add('Text Message Sent');
        communicationOR.add('Time Lapse - Automated Process');
        communicationOR.add('Unable to Reach');
        communicationOR.add('Visit No-Show');
        communicationOR.add('Wrong Phone Number');
        
        //Creting Tasks.
        List<Task> taskList = new List<Task>();
        For(Integer i=0; i<communicationOR.size(); i++){
            Task tsk = new Task();
            tsk.WhoId = leadList.get(i).Id;
            tsk.Subject = 'Call';
            tsk.CommunicationOutcomeReason__c = communicationOR.get(i);
            tsk.ActivityDate = Date.today();
            tsk.Type = 'Other';
            taskList.add(tsk);
        } 
        
        Map<Id, Task> mapSObj = new Map<Id, Task>();
        for(Task tasks : taskList){
            mapSObj.put(tasks.Id, tasks);
        }
        
        if(!mapSObj.isEmpty()){
            insert mapSObj.values();
        }     
        
        
        Test.stopTest();
    }
    
}