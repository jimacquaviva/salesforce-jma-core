@isTest
public class CustomFunctionImplementation_Test {
	  
    @isTest
    public static void verifyListWithTwoArguments(){
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
		
        List<Object> listObjects = new List<Object>();
        listObjects.add((Object) 'abcdefghijklmnop');
        listObjects.add((Object) 'ijk');
        input.put('arguments', listObjects );
        
        test.startTest();
        CustomFunctionImplementation obj = new CustomFunctionImplementation();
        boolean callResult = obj.invokeMethod('split', input, output, options);
        test.stopTest();
        System.assertEquals('{"Split1":"lmnop","Split0":"abcdefgh"}', JSON.serialize(output.get('result')));
    }
    
    @isTest
    public static void verifyListWithFourArguments(){
        Map<String, Object> input = new Map<String, Object>();
        Map<String, Object> output = new Map<String, Object>();
        Map<String, Object> options = new Map<String, Object>();
		
        List<Object> listObjects = new List<Object>();
        listObjects.add((Object) 'abcdefghijklmnop');
        listObjects.add((Object) 'ijk');
        listObjects.add((Object) 'efg');
        listObjects.add((Object) 'ij');
        listObjects.add((Object) 'jk');
        input.put('arguments', listObjects );
        
        test.startTest();
        CustomFunctionImplementation obj = new CustomFunctionImplementation();
        boolean callResult = obj.invokeMethod('split', input, output, options);
        Object obj1 = output.get('result');
        test.stopTest();
        System.assertEquals('{"ij":"lmnop","efg":"abcdefgh"}', JSON.serialize(obj1));
    }
}