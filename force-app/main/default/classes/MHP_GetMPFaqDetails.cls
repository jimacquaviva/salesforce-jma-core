global with sharing class MHP_GetMPFaqDetails implements vlocity_ins.VlocityOpenInterface {
    public Boolean invokeMethod(String methodName, Map < String, Object > input, Map < String, Object > outMap, Map < String, Object > options) {
        if (methodName.equals('GetKnowledgeFAQRecords')) {
            GetKnowledgeFAQRecords(input, outMap, options);
        }
        return true;
    }

    public void GetKnowledgeFAQRecords(Map < String, Object > input, Map < String, Object > outMap, 
                                                      	Map < String, Object > options) {
       
        Knowledge__kav mpFAQ = [Select Id, Content__c, Title, Summary,UrlName from Knowledge__kav where UrlName= 'mp-FAQ' limit 1];
        
        System.debug('Faq Records ---> ' +mpFAQ );

        
        outMap.put('mpFAQ',mpFAQ);
    }
}