@isTest
private class VlocityUtils_mhpTests{
    @istest
	//Map<String, Object> options = new Map<String, Object>();
	//Map<String, object> outputMap = new Map<String, object>();
		
    private static void testMethodPositive(){
		//options.put('recordId','500');
        //VlocityUtils_mhp.findSObjectNameFromRecordIdPrefix(options,outputMap);
        //System.assertEquals(objectName,'Case');
    }
    @isTest
    private static void testMethodNegative(){
		//options.put('recordId','500');
        //VlocityUtils_mhp.findSObjectNameFromRecordIdPrefix(options,outputMap);
        //System.assertNotEquals(objectName,'Account');
    }
    @isTest
    private static void testMethodNull(){
		//options.put('recordId','101');
        //VlocityUtils_mhp.findSObjectNameFromRecordIdPrefix(options,outputMap);
        //System.assertEquals(objectName,'');
    }
    @isTest
    private static void testMethodException(){
		//options.put('recordId','10');
        //VlocityUtils_mhp.findSObjectNameFromRecordIdPrefix(options,outputMap);
        //System.assertEquals(objectName,'');
    }
}