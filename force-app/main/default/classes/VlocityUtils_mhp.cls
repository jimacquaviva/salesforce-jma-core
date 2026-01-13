global without Sharing class VlocityUtils_mhp implements vlocity_ins.VlocityOpenInterface{
    
    global Boolean invokeMethod(String methodName, Map<String,Object> inputMap, Map<String,Object> outputMap, Map<String,Object> options)
    {
        Boolean result = true;
        
        if (methodName.equalsIgnoreCase('findSObjectName')){
            findSObjectNameFromRecordIdPrefix(options,outputMap);
        }
      return result;
    }
    
    global void findSObjectNameFromRecordIdPrefix(Map<String, Object> options,Map<String, object> outputMap){
        String recordIdOrPrefix = (String)options.get('recordId');
        String objectName = '';
        try{
            //Get prefix from record ID
            //This assumes that you have passed at least 3 characters
            String myIdPrefix = String.valueOf(recordIdOrPrefix).substring(0,3);
             
            //Get schema information
            Map<String, Schema.SObjectType> gd =  Schema.getGlobalDescribe(); 
             
            //Loop through all the sObject types returned by Schema
            for(Schema.SObjectType stype : gd.values()){

                //if (!sObj.contains('__')) to exclude managed package objects

                Schema.DescribeSObjectResult r = stype.getDescribe();
                String prefix = r.getKeyPrefix();
                System.debug('Prefix is ' + prefix);
                 
                //Check if the prefix matches with requested prefix
                if(prefix!=null && prefix.equals(myIdPrefix)){
                    objectName = r.getName();
                    System.debug('Object Name! ' + objectName);
                    break;
                }
            }
        }catch(Exception e){
            System.debug(e);
        }
        outputMap.put('SObjectName', objectName);
    }
}