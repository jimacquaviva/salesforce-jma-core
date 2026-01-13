/**
 * @description       : 
 * @author            : ChangeMeIn@UserSettingsUnder.SFDoc
 * @group             : 
 * @last modified on  : 01-21-2022
 * @last modified by  : ChangeMeIn@UserSettingsUnder.SFDoc
**/

/***************************************************************
Author       :  Silverline
Class Name   :  SL_AddRowNumberToDatatableTest
Date Created :  21st January 2022
Description  :  Test class for the SL_AddRowNumberToDatatable class.
***************************************************************/
@isTest
public with sharing class SL_AddRowNumberToDatatableTest {
    
    public static string remoteActionInputData;

    /***************************************************************
    Method name : invokeMergeDataMethod
    Param 1     : No Params.
    Return Type : void
    Description : coverage of positive scenario of merge the list of JSON array to single array.
    ***************************************************************/
    @isTest
    public static void invokeAddRowNumberMethodSuccess(){
        
        remoteActionInputData = 
            '{'+
                '"Options": {'+
                    '"inputResponse": {'+
                        '"fields": ['+
                            '{'+
                                '"name": "recRowNumber",'+
                                '"label": "Rank",'+
                                '"dataType": "Integer",'+
                                '"sortable": "true",'+
                                '"searchable": "true"'+
                            '}'+
                        '],'+
                        '"values": ['+
                            '{'+
                                '"AppsPerMonth": "0",'+
                                '"AppsPerQuarter": "0",'+
                                '"AppsPerDay": "0",'+
                                '"RepName": "Sridhar Gundu"'+
                            '}'+
                        ']'+
                    '}'+
                '},'+
                '"Input": {'+
                    '"DRE_getPeerScoreCardDetails": {'+
                        '"fields": ['+
                            '{'+
                                '"name": "recRowNumber",'+
                                '"label": "Rank",'+
                                '"dataType": "Integer",'+
                                '"sortable": "true",'+
                                '"searchable": "true"'+
                            '}'+
                        '],'+
                        '"values": ['+
                            '{'+
                                '"AppsPerMonth": "0",'+
                                '"AppsPerQuarter": "0",'+
                                '"AppsPerDay": "0",'+
                                '"RepName": "Sridhar Gundu"'+
                            '}'+
                        ']'+
                    '}'+
                '}'+
            '}';
        
        System.debug('remoteActionInputData -->'+ remoteActionInputData);
        Map<String, Object> inputData = (Map<String, Object>) JSON.deserializeUntyped(remoteActionInputData);
        Map<String, Object> testOutPut = new Map<String, Object>();
        Map<String, Object> testInPut = (Map<String, Object>) inputData.get('Input');
        Map<String, Object> testOptions = (Map<String, Object>) inputData.get('Options');

        Test.startTest();
	    	SL_AddRowNumberToDatatable obj = new SL_AddRowNumberToDatatable();
        	Object addRowNumberToTableResult = obj.invokeMethod('appendRowNumberToTable', testInPut, testOutPut , testOptions);
        	
            System.assertEquals(true, addRowNumberToTableResult);
        Test.stopTest();
    }
}