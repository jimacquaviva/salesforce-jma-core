/******************************************************************
Author       :  Silverline
Class Name   :  MHP_CustomFunction
Date Created :  8th, Dec 2022
Description  :  Class to encode Speciality value for Search For Provider in Provider 360
**********************************************************************/
global class MHP_CustomFunction implements Callable {
    /*
        inputs - arguments - List<Object> of passed in arguments
        output - result - The result of the Function being called. Supports single Object values, List<Object> or Map<String, Object>
    */
    public static Object call(String action, Map<String, Object> args) {

        Map<String, Object> input = (Map<String, Object>)args.get('input');
        Map<String, Object> output = (Map<String, Object>)args.get('output');
        Map<String, Object> options = (Map<String, Object>)args.get('options');

        return invokeMethod(action, input, output, options);
    }
    global static Boolean invokeMethod(String methodName, Map<String, Object> inputs, Map<String, Object> output, Map<String, Object> options){
       
        if (methodName == 'enCodeString')
        {
            List<Object> arguments = (List<Object>)inputs.get('arguments');
            output.put('result', (Object)enCodeString(arguments));
        }else if (methodName == 'deCodeString')
        {
            List<Object> arguments = (List<Object>)inputs.get('arguments');
            output.put('result', (Object)deCodeString(arguments));
        }
        return true;
    }
    static String enCodeString( List<Object> arguments){
       
          String tempString = (String)arguments[0];
          String result = EncodingUtil.urlEncode(tempString, 'UTF-8');
        return result;
    }
     static String deCodeString( List<Object> arguments){
       
          String tempString = (String)arguments[0];
          String result = EncodingUtil.urlDecode(tempString, 'UTF-8');
        return result;
    }
}