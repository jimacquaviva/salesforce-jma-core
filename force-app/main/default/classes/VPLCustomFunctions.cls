global with sharing class VPLCustomFunctions implements Vlocity_ins.VlocityOpenInterface {

    global Boolean invokeMethod(String methodName,
                                Map<String,Object> inputMap,
                                Map<String,Object> outputMap,
                                Map<String,Object> options) 
    {
        system.debug(':::methodName: ' + methodName);
        system.debug(':::inputMap: ' + inputMap);
        system.debug(':::options: ' + options);

        // Protect methods that potentially use arguments when none are sent in
        List<Object> arguments = new List<Object>();
        if ( !(inputMap.get('arguments')==null)){
            arguments = (List<Object>) inputMap.get('arguments');
        } 
system.debug(':::args: ' + arguments);
//// DR Functions
        if(methodName == 'dateFromEpoch')
        {
            outputMap.put('result', dateFromEpoch(arguments));
        }
//// RemoteActions
        else if(methodName == 'processCredential')
        {
            return processCredential(inputMap, outputMap, options);
        }
        else if(methodName == 'processAddresses')
        {
            return processAddresses(inputMap, outputMap, options);
        }
 
        return true;
     }
        
    private DateTime dateFromEpoch (List<Object> arguments)
    {
        DateTime dt;
        if ( arguments[0] != null ) {
            String strSecs = string.valueOf(arguments[0]) + '000';
       //  system.debug(':::s: ' + strSecs);
            Long lgMilli = Long.valueOf(strSecs);
       //  system.debug(':::l: ' + lgMilli);
            dt = DateTime.newInstance(lgMilli);
         system.debug(':::dt: ' + dt);
        }
        return dt;            
    }
    
    private Boolean processCredential (Map<String,Object> inputMap,
                                Map<String,Object> outputMap,
                                Map<String,Object> options)
    {
        List<Object> ret = new List<Object>();
        ret = (List<Object>) inputMap.get('results');
//system.debug(':::ret: ' + ret);
        Id contactId = (Id) inputMap.get('ContactId');

        Map<String,Object> results = new Map<String,Object>();
        results = (Map<String,Object>)ret[0];       

        Map<String,Object> basic = new Map<String,Object>();
        basic = (Map<String,Object>) results.get('basic');

        String credential =  (String)basic.get('credential');  
system.debug(':::credential: ' + credential);
        List<String> creds1 = credential.split('\\,');
        set<String> creds2=new set<String>();
        List<String> creds=new List<String>();
        creds2.addAll(creds1);
system.debug(':::creds: ' + creds);
        List<Vlocity_ins__ProviderEducation__c> lst = new List<Vlocity_ins__ProviderEducation__c>();
       List<Vlocity_ins__ProviderEducation__c> existingList=[SELECT ID,NAME,Vlocity_ins__ContactId__c FROM Vlocity_ins__ProviderEducation__c WHERE Vlocity_ins__ContactId__c=:contactId];
        List<string> existingCred=new List<string>();
        for(Vlocity_ins__ProviderEducation__c ed:existingList){
           existingCred.add(ed.Name);
        }
        
        for(String obj: creds2){
            if(!existingCred.Contains(obj)){
                creds.add(obj);
            }
        }
        
        
        //adding the jsonINput stuff with idea to send back to VIP and then DR can control input to ProviderEducation with proper UserKey
        // code as is works but will insert the ProviderEd records multiple times.  Haven't finished and the org is busy with someone else 5/2 pm
        String jsonInput = '[ ';
        for (String item : creds){
            Vlocity_ins__ProviderEducation__c ed = new Vlocity_ins__ProviderEducation__c (
                Name = item,
                Vlocity_ins__ContactId__c = contactId
                );
            lst.add(ed);
            jsonInput += ' {"credential" : ';
            jsonInput += ' "' + item + ' "} ,' ;
        }
        jsonInput = jsonInput.left(jsonInput.length()-1);
        jsonInput += ' ]';
    system.debug(':::jsonInput: ' + jsonInput);
    
       insert lst;
      outputMap.put('Creds',jsonInput);
      
        
        return true;                            
    }
    
    private Boolean processAddresses(Map<String,Object> inputMap,
                                Map<String,Object> outputMap,
                                Map<String,Object> options)
    {
        Id contactId = (Id)inputMap.get('ContactId');
system.debug(':::contId: ' + contactId);

        List<Object> ret = new List<Object>();
        ret = (List<Object>) inputMap.get('results');
//system.debug(':::ret: ' + ret);

        Map<String,Object> results = new Map<String,Object>();
        results = (Map<String,Object>)ret[0];       
//system.debug(':::results: ' + results);

        List<Object> addresses = new List<Object>();
        addresses = (List<Object>)results.get('addresses');       
system.debug(':::adds: ' + addresses);

        Map<String,Object> addr1 = (Map<String,Object>) addresses[0];
        Map<String,Object> addr2 = (Map<String,Object>) addresses[1];
//system.debug(':::addr1: ' + addr1);
        
        Contact cont = [SELECT LastName, MailingCity, MailingCountry, MailingState, MailingStreet, MailingPostalCode,
            OtherCity, OtherCountry, OtherState, OtherStreet, OtherPostalCode, Phone, OtherPhone
            FROM Contact WHERE Id = :contactId];

        cont.OtherStreet        = (String)addr1.get('address_1');
        if ((String)addr1.get('address_2') != null){
            cont.OtherStreet += ', ';
            cont.OtherStreet += (String)addr1.get('address_2');
        }
        cont.OtherCity          = (String)addr1.get('city');
        cont.OtherState         = (String)addr1.get('state');
        cont.OtherPostalCode    = (String)addr1.get('postal_code');
        cont.OtherCountry       = (String)addr1.get('country_name');
        cont.OtherPhone         = (String)addr1.get('telephone_number');

        cont.MailingStreet      = (String)addr2.get('address_1');
        if ((String)addr2.get('address_2') != null){
            cont.MailingStreet += ', ';
            cont.MailingStreet += (String)addr2.get('address_2');
        }
        cont.MailingCity        = (String)addr2.get('city');
        cont.MailingState       = (String)addr2.get('state');
        cont.MailingPostalCode  = (String)addr2.get('postal_code');
        cont.MailingCountry     = (String)addr2.get('country_name');
        cont.Phone              = (String)addr2.get('telephone_number');
system.debug(':::cont: ' + cont);
        try {
            update cont; 
        } catch(exception ex){
            system.debug(':::error'+ ex.getmessage());
        }

        return true;
    }
        
 }