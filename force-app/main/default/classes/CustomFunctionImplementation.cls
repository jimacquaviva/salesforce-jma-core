global class CustomFunctionImplementation implements vlocity_ins.VlocityOpenInterface
{
    /*
        inputs - arguments - List<Object> of passed in arguments
        output - result - The result of the Function being called. Supports single Object values, List<Object> or Map<String, Object>
    */
    global Boolean invokeMethod(String methodName, Map<String, Object> inputs, Map<String, Object> output, Map<String, Object> options)
    {
        
        /*
            Split Returns a Map<String, Object of values. Not all functions will be able to handle Map<String, Object> results,
            so be careful when using these functions.
            In a DataRaptor Transform step returning a Map<String, Object> from a Formula will result in applying that Map to the
            JSON Data at the FormulaResultPath. See https://vlocity.atlassian.net/wiki/display/RAP/Transforms
        */
       if (methodName == 'split')
        {
            List<Object> arguments = (List<Object>)inputs.get('arguments');
            output.put('result', split(arguments));
        }
        return true;
    }
    
    Map<String, String> split(List<Object> arguments)
    {
        Map<String, String> result = new Map<String, String>();
        String toSplit = (String)arguments[0];
        String splitters = (String)arguments[1];
        String splitter ='';
        If(splitters == 'Pipesplit'){
            splitter ='\\|';
        }
        else{
            splitter = splitters;
        }
        List<String> splitList = toSplit.split(splitter);
       // List<String> splitList = toSplit.split('\\|');
        for (Integer i = 0; i < splitList.size(); i++)
        {
            if (arguments.size() > i+2)
            {
                result.put((String)arguments[i+2], splitList[i]);
            }
            else
            {
                result.put('Split'+i, splitList[i]);
            }
        }
        return result;
    }
}