public class CareDiagnosisDomain {
    
    public static void onAfterInsert(List<CareDiagnosis> insertList){
        Set<Id> caseIds = new Set<Id>();        
        for(CareDiagnosis cri : insertList) {
            caseIds.add(cri.CareRequestCaseId ); 
        }
        
        InterqualHelper.calculateDiagnosticServiceFields(caseIds);        
    }
}