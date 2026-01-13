/***
 * @description Controller for the Lightning Component fieldSetViewEdit. Returns the object's field set to the Lightning Component based on the parameters passed in.
 */
public with sharing class FieldSetViewEditController {
    @AuraEnabled
    public static String getFieldsGroupedBySObject(String recordId, String fieldSetName, String sObjectName) {
        if (String.isBlank(fieldSetName)) {
            throw new AuraHandledException('Field Set View Edit Component Error: The name of the Field Set cannot be blank. Please contact your admin to resolve this error.');
        }

        if (String.isBlank(sObjectName)) {
            throw new AuraHandledException('Field Set View Edit Component Error: The Object API Name cannot be blank. Please contact your admin to resolve this error.');
        }

        String result = FieldSetViewEditDTO.getFieldSetObjects(recordId, fieldSetName, sObjectName);

        return result;
    }

    @AuraEnabled
    public static String getFieldsGroupedBySObjectOnRelated(String recordId, String fieldSetName, String sObjectName, String relatedSObjectName) {
        String relatedSObjectString = getRelatedSObjectNameFromRelatedField(sObjectName, relatedSObjectName);
        String strQuery = 'SELECT ' + relatedSObjectName + ' FROM ' + sObjectName + ' WHERE Id = ' + ':recordId';
        List<SObject> result = Database.query(strQuery);
        if (result.size() > 0) {
            String newRecordId = (String) result[0].get(relatedSObjectName);
            return getFieldsGroupedBySObject(newRecordId, fieldSetName, relatedSObjectString);
        } else {
            throw new AuraHandledException('Field Set View Edit Component Error: Related SObject not found. Please contact your admin to resolve this error.');
        }
    }

    private static String getRelatedSObjectNameFromRelatedField(String sObjectName, String relatedSObjectName) {
        return Schema.getGlobalDescribe().get(sObjectName).getDescribe().fields.getMap().get(relatedSObjectName).getDescribe().getReferenceTo()[0].getDescribe().getName();
    }
}