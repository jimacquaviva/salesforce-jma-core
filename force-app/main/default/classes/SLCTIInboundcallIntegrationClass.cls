public class SLCTIInboundcallIntegrationClass {
    Public String varAni = '';
    Public String varInteractionId = '';
    
    public SLCTIInboundcallIntegrationClass(){
        this.varAni = ApexPages.currentPage().getParameters().get('ani');
        this.varInteractionId  = ApexPages.currentPage().getParameters().get('InteractionId');
    }
    public pagereference callSearchOS(){
         String sfdcURL = URL.getSalesforceBaseUrl().toExternalForm() + '/';
         PageReference pageRef = new PageReference(sfdcURL+'lightning/cmp/vlocity_ins__vlocityLWCOmniWrapper?c__target=c:mHPM360VerificationLauncherEnglish&c__layout=lightning&c__ANI='+varAni+'&c__interactionId='+varInteractionId+'&c__tabIcon=custom:custom18');
        return pageRef;
    }
}