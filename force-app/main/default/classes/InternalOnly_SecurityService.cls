global with sharing class InternalOnly_SecurityService implements vlocity_ins.VlocityOpenInterface2
{
   public Boolean invokeMethod(
       String methodName,
       Map<String, Object> inputs,
       Map<String, Object> outputs,
       Map<String, Object> options)
   {
       try {
           if (methodName == 'encryptIfNecessary') {
               return encryptIfNecessary(inputs, outputs, options);
           }
           if (methodName == 'decryptIfNecessary') {
               return decryptIfNecessary(inputs, outputs, options);
           }
           if (methodName == 'encrypt') {
               return encrypt(inputs, outputs, options);
           }
           if (methodName == 'decrypt') {
               return decrypt(inputs, outputs, options);
           }
           
       } catch (Exception e) {
           outputs.put('Error', e.getMessage());
           outputs.put('ErrorLine', e.getLineNumber());
           outputs.put('ErrorType', e.getTypeName());
           outputs.put('MethodName', methodName);
           system.debug('ERROR: ------> ' + e);
       }

       return false;
   }

   private Boolean encrypt(
       Map<String,Object> inputs,
       Map<String,Object> outputs,
       Map<String,Object> options)
   {
       String unencryptedStringValue = (String) inputs.get('unencryptedStringValue');
       outputs.put('encryptedString', vlocity_ins.UserSecurity.encrypt(unencryptedStringValue));
       return true;
   } 
    
   private Boolean encryptIfNecessary(
       Map<String,Object> inputs,
       Map<String,Object> outputs,
       Map<String,Object> options)
   {
       String unencryptedString = (String) inputs.get('unencryptedString');
       outputs.put('encryptedStringIfNecessary', vlocity_ins.UserSecurity.encryptIfNecessary(unencryptedString));
       return true;
   }
   
   private Boolean decrypt(
       Map<String,Object> inputs,
       Map<String,Object> outputs,
       Map<String,Object> options)
   {
       String encryptedAndEncodedString = (String) inputs.get('encryptedAndEncodedString');
       outputs.put('decryptedString', vlocity_ins.UserSecurity.decrypt(encryptedAndEncodedString));
       return true;
   } 
    
   private Boolean decryptIfNecessary(
       Map<String,Object> inputs,
       Map<String,Object> outputs,
       Map<String,Object> options)
   {
       String possiblyEncryptedString = (String) inputs.get('possiblyEncryptedString');
       outputs.put('decryptedStringIfNecessary', vlocity_ins.UserSecurity.decryptIfNecessary(possiblyEncryptedString));
       return true;
   }
}