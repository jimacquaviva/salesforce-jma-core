public class InterQualHelper {

    public static void calculateDiagnosticServiceFields(Set<Id> caseIds){
        
        List<Case> casewithDiagnosticAndServiceCods = new List<Case>();
        casewithDiagnosticAndServiceCods = [select id, (select id,ProcedureCodeFormula__c from CareRequestItems ), (select id, FormulaDiagnosisCode__c from CareDiagnoses ) from Case where id in :caseIds];
        Set<String> diagnosisCodes = new Set<String>();
        Set<String> serviceCodes = new Set<String>();
        
        Map<Id,InterQualFieldsWrapper> caseWithInterQualWrapper = new Map<Id,InterQualFieldsWrapper>();
        
        for(case csRec:casewithDiagnosticAndServiceCods){
            diagnosisCodes.clear();
            serviceCodes.clear();
            
            for(CareDiagnosis dc:csRec.CareDiagnoses){
                diagnosisCodes.add(dc.FormulaDiagnosisCode__c);
            }
            
            for(CareRequestItem cr:csRec.CareRequestItems){
                serviceCodes.add(cr.ProcedureCodeFormula__c);
            }
            InterQualFieldsWrapper wrp = new InterQualFieldsWrapper();
            wrp.diagnosisCodes = diagnosisCodes;
            wrp.serviceCodes = serviceCodes;
            
            caseWithInterQualWrapper.put(csRec.id,wrp);          
        }
        
        List<Case> caseInterQualFieldsToUpdate = new List<Case>();
        for(Id csId : caseWithInterQualWrapper.keySet()){
            Case csInterQual = new Case(id=csId);
            csInterQual.iqmrs__InterQual_Codes_To_Evaluate__c = Json.serialize(caseWithInterQualWrapper.get(csId));
            caseInterQualFieldsToUpdate.add(csInterQual);
        }      
        
        update caseInterQualFieldsToUpdate;
    }
    
    
    public class InterQualFieldsWrapper{
        public Set<String> diagnosisCodes;
	    public Set<String> serviceCodes;
    }    
}