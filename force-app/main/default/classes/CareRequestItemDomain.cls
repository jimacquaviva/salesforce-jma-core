public class CareRequestItemDomain {
    
    public static void onAfterInsert(List<CareRequestItem> insertList){
        Set<Id> caseIds = new Set<Id>();        
        for(CareRequestItem cri : insertList) {
            caseIds.add(cri.CareRequestCaseId ); 
        }
        
        InterqualHelper.calculateDiagnosticServiceFields(caseIds);        
    }
}