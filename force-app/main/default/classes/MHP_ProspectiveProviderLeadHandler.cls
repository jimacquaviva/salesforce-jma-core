public class MHP_ProspectiveProviderLeadHandler {
    
    @invocableMethod(label='Add UniquePassCode')
    public static void uniquePassCode(list<Id> leadIds){
        List<Lead> providers;
        List<Lead> updateProviders = new List<Lead>();
        
        if(!leadIds.isEmpty()){
            providers = [SELECT Id, VerificationCode__c FROM Lead WHERE Id IN :leadIds];
        }
        
        for (Lead ld : providers){
            Blob b = Crypto.GenerateAESKey(128);
            String h = EncodingUtil.ConvertTohex(b);
            String code = h.SubString(0,8);
            Ld.VerificationCode__c = code.toUpperCase();
            updateProviders.add(ld);
        }
        
        update updateProviders;
    }
}