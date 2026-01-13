/********************************************************************************
* ClassName : MHP_RetrieveSiteDetails_Test
* Author : Metroplus team.
* Description: This class is a test class for the main class MHP_RetrieveSiteDetails - 
*********************************************************************************/
@isTest
private class MHP_RetrieveSiteDetails_Test 
{
    @isTest static void testMethod1() {
        MHP_RetrieveSiteDetails customObj = new MHP_RetrieveSiteDetails();
        customObj.invokeMethod('GetSiteName', new Map<String, Object>(), new Map<String, Object>(), new Map<String, Object>());
    }
 
}