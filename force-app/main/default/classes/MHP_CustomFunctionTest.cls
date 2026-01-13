/**********************************************************************
Author       :  Silverline
Class Name   :  MHP_CustomFunctionTest
Date Created :  30th, Nov 2022
Description  :  TestClass for MHP_CustomFunction
**********************************************************************/
@isTest
public class MHP_CustomFunctionTest {
     @isTest
    public static void encodeString(){
        Object caseRecord = new case();
        
        
        Map<String,Object> mapAllInputs = new Map<String,Object>();
        mapAllInputs.put('arguments',new List<Object>{'Adolescent & Medicine'});
        Map<String, Object> output = new Map<String,Object>();
        Map<String, Object> options = new Map<String,Object>();
        Map<String,Object> mapLists = new Map<String,Object>();
        mapLists.put('input', (Object)mapAllInputs);
        mapLists.put('output', (Object)output);
        mapLists.put('options', (Object)options);
    
    
        Test.startTest();
        object invokeEncoded = MHP_CustomFunction.call('enCodeString',mapLists);
        object invokeDecoded = MHP_CustomFunction.call('deCodeString',mapLists);
        Test.stopTest();
         System.Assert(invokeEncoded == true, 'encoded');
         System.Assert(invokeDecoded == true, 'decoded');
         
    }
}