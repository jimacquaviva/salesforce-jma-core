/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 01-21-2022
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/

/***************************************************************
Author       :  Silverline
Class Name   :  SL_AddRowNumberToDatatable
Date Created :  21st January 2022
Description  :  Logic to append the row number to the records from SOQL query.
***************************************************************/
global with sharing class SL_AddRowNumberToDatatable implements vlocity_ins.VlocityOpenInterface {
    
    private String APPENDROWNUMBERTOTABLE = 'appendRowNumberToTable';
    private String INPUTRESPONSE= 'inputResponse';
    private String VALUES = 'values';
    private String RECROWNUMBER= 'recRowNumber';
    private String TABLEDATAWITHROWNUMBER = 'tableDataWithRowNumber';
    private String DEBUGERRORSTRING = 'Class==>SL_AddRowNumberToDatatable; Method==>appendRowNumberToTable; Exception==>';
    private String ERROR = 'Error';

    /***************************************************************
    Method name : invokeMethod
    Param 1     : methodName, input, outMap, options.
    Return Type : Boolean
    Description : Invoke the methods based on the method name speficied from IP/LWC.
    ***************************************************************/
    public Boolean invokeMethod(String methodName, Map<String,Object> input, Map<String,Object> outMap, Map<String,Object> options) {
        Boolean result=false;
        
        if (methodName.equals(APPENDROWNUMBERTOTABLE))
            result = appendRowNumberToTable(input, outMap, options);
        
        return result;
    }
    
    /***************************************************************
    Method name : submitOrderId
    Param 1     : methodName, inputMap, outMap, options.
    Return Type : Boolean
    Description : Logic to append the row number to the records from SOQL query.
    ***************************************************************/
    private boolean appendRowNumberToTable(Map<String,Object> inputMap, Map<String,Object> outMap, Map<String,Object> options) {
        try{
            
            Map <string,Object> respMap = (Map <string, Object >)options.get(INPUTRESPONSE);
            
            List<Map<String, Object>> peerRecords = new List<Map<String, Object>>();
            for (Object instance : (List<Object>)respMap.get(VALUES))
                peerRecords.add((Map<String, Object>)instance);
            
            Integer count = 1;
            for(Map<String, Object> objPeer : (List<Map<String, Object>>)peerRecords){

                objPeer.put(RECROWNUMBER, count);
                count++;
            }

            outMap.put(TABLEDATAWITHROWNUMBER,respMap);
            return true;
        }        
        catch(Exception e){ 
            outMap.put(Error, e);  System.debug(DEBUGERRORSTRING + e);   return false; 
        }
    }
}