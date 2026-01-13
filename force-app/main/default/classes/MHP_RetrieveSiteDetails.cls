/********************************************************************************
* ClassName : MHP_RetrieveSiteDetails
* Author : Metroplus team.
* Description: This is to get Site details.
*********************************************************************************/
global with sharing class MHP_RetrieveSiteDetails implements vlocity_ins.VlocityOpenInterface{  
    /***************************************************************************
    * MethodName: invokeMethod
    * Description: Pass the method name to run
    **************************************************************************/
    private final string GETSITENAME = 'GetSiteName';
    private final string SITENAME = 'SiteName';
    global Boolean invokeMethod(String methodName, Map<String, Object> inputs, Map<String, Object> output, Map<String, Object> options) { 
        try{
            if (methodName == GETSITENAME){                
                String nwid = Network.getNetworkId();
                Network netRec = new Network();
                try{
                    netRec = [SELECT Name FROM Network WHERE Id = :nwid];                    
                }catch(Exception e){}                
                output.put(SITENAME, netRec.name); 
            }
        }catch(exception e){system.debug('Error: '+e);}
        return true;
    }
}