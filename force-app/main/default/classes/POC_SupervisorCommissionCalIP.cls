Public Class POC_SupervisorCommissionCalIP {    

    public ProducerPerformance__c prodperfor {get; set;}
    public Id Id { get; set; }
    public String producer { get; set; }
    public String year { get; set; }
    public String quarter { get; set; }
    public String ESRLevel { get; set; }
    public POC_SupervisorCommissionCalIP(ApexPages.StandardController controller) {
        prodperfor =  (ProducerPerformance__c) controller.getRecord();
        Id = prodperfor.Id;
        
        }
        
    public PageReference SupervisorCommissionCalIP()
    {       
        String procedureName = 'Commission_Supervisor';
        Map <String, Object> ipInput = new Map <String, Object> ();
        Map <String, Object> ipOutput = new Map <String, Object> ();
        Map <String, Object> ipOptions = new Map <String, Object> ();
        
        ProducerPerformance__c ppRec = [SELECT Id,Producer__c,Month__c,Year__c FROM ProducerPerformance__c Where id=:Id];
        ipInput.put('producerId', ppRec.Producer__c);
        ipInput.put('year', ppRec.Year__c);
        ipInput.put('performancemonth', ppRec.Month__c);
       
        
      
        
        system.debug('****'+ ipInput);
        ipOutput = (Map <String, Object>) vlocity_ins.IntegrationProcedureService.runIntegrationService(procedureName, ipInput, ipOptions);
        
        PageReference pg = new PageReference('/'+Apexpages.currentPage().getParameters().get('Id'));
        //PageReference pg = new PageReference('/lightning/r/ProducerPerformance__c/a8n2g000000PmbtAAC/view');
        pg.setRedirect(true); return pg; 
    }
    }