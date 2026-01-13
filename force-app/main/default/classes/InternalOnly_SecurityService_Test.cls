@isTest
private class InternalOnly_SecurityService_Test {
    
    @isTest
    static void setMemberDetails_test() {
        Map<String,Object> inputMap = new Map<String,Object>();
        inputMap.put('unencryptedStringValue','abcd');
        inputMap.put('unencryptedString','abcd');
        inputMap.put('encryptedAndEncodedString','abcd');
        inputMap.put('possiblyEncryptedString','abcd');
        InternalOnly_SecurityService encryptDecryptService = new InternalOnly_SecurityService();
        encryptDecryptService.invokeMethod('encryptIfNecessary',inputMap,new Map<String,Object>(),new Map<String,object>());
        encryptDecryptService.invokeMethod('decryptIfNecessary',inputMap,new Map<String,Object>(),new Map<String,object>());
        encryptDecryptService.invokeMethod('encrypt',inputMap,new Map<String,Object>(),new Map<String,object>());
        encryptDecryptService.invokeMethod('decrypt',inputMap,new Map<String,Object>(),new Map<String,object>());
    }

}