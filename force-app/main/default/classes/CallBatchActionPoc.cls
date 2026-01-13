global with sharing class CallBatchActionPoc implements vlocity_ins.VlocityOpenInterface{
   
    global boolean invokeMethod(String methodName,Map<String,Object> input,Map<String,Object> output,Map<String,Object> options){
        Boolean result=true;
        try{
            if(methodName.equalsIgnoreCase('createCasesForAccount')){
                createCasesForAccount(input,output,options);
          
            }else{
                output.put('result', '');
            }
        }catch(Exception e){
            return false;
        }
        return result;
    }
    
    public static void createCasesForAccount(Map<String,Object> input,Map<String,Object> output,Map<String,Object> options) {
        //string accountId = (string)input.get('AccountId');
        BatchActionPOC batch = new BatchActionPOC();
        Id batchJobId = Database.executeBatch(batch, 200);
        output.put('result',JSON.deserializeUntyped(JSON.serialize(batch)));
    }
}