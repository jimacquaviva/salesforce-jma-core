global class GP_PicklistController implements vlocity_ins.VlocityOpenInterface {
    public Boolean invokeMethod(String methodName, Map < String, Object > input, Map < String, Object > outMap, Map < String, Object > options) {
        if (methodName.equals('PopulateTrainingVideoPicklist')) {
            PopulateTrainingVideoPicklist(input, outMap, options);
        }
        return true;
    }
    // Get All Training Video records when the Omniscript is compiled.
    public void PopulateTrainingVideoPicklist(Map < String, Object > input, Map < String, Object > outMap, Map < String, Object > options) {
        
        String my_sObject = (string) input.get('sourceSobject');
        String labelField = (string) input.get('labelField');
        String valueField = (string) input.get('valueField');
   		
       // String whereClause = (String) input.get('whereClause');
       // system.debug(whereClause);
		
        
         List < Map < String, Object >> UIoptions = new List < Map < String, Object >> ();
        
        string query = 'select ' + labelField  + ', ' + valueField +' FROM ' + my_sObject; 
   	
    //    if(!string.isEmpty(whereClause)){
    //        query = query + ' ' + whereClause;
    //    }
        
        
       // system.debug('query===='+query);
        
    	List<sObject> videos= Database.query(query);
      
   
         
        for ( sObject vid : videos){
         
            Map < String, Object > tempMap = new Map < String, Object > ();
            tempMap.put('label', vid.get(labelField));
            tempMap.put('value', vid.get(valueField));
            UIoptions.add(tempMap);
        }
        outMap.put('options', UIoptions);
        system.debug('Here is outputttddddddddddddddddddddd ' + UIoptions);
    }

  
    
}