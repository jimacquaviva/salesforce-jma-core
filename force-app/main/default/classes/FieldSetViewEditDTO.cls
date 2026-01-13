/***
 * @description Retrieves the field set of a given object and wraps it in a DTO
 */
public with sharing class FieldSetViewEditDTO {
    public static List<FieldSetField> mockFieldSetMemberList = new List<FieldSetField>();

    /***
     * @description Retrieves the field set from the given object
     *
     * @param recordId The Id of the record for the field set
     * @param fieldSetName The name of the field set to be searched for
     * @param sObjectName The name of the sObject for which the field set exists on
     *
     * @return A serialized list of fieldSetObjects
     */
    public static String getFieldSetObjects(String recordId, String fieldSetName, String sObjectName) {
        List<FieldSetField> fieldSetMembers = getFieldSetMembers(fieldSetName, sObjectName);
        Map<String, FieldSetObject> fieldSetObjects = initializeFieldSetObjects(sObjectName, fieldSetMembers);
        Map<String, Object> resultMap = getRelatedRecords(recordId, sObjectName, fieldSetObjects)[0].getPopulatedFieldsAsMap();
        getRelatedRecordIdsAndRecordTypes(sObjectName, fieldSetObjects, resultMap);
        return JSON.serialize(fieldSetObjects.values());
    }

    private static List<FieldSetField> getFieldSetMembers(String fieldSetName, String sObjectName) {
        List<FieldSetField> fieldSetMembers = new List<FieldSetField>();
        Map <String, Schema.SObjectType> schemaMap = Schema.getGlobalDescribe();
        Map<String, Schema.FieldSet> fsMap;
        Schema.FieldSet fieldset;

        if (sObjectName != null && schemaMap.get(sObjectName) != null) {
            fsMap = schemaMap.get(sObjectName).getDescribe().fieldSets.getMap();
            fieldset = fsMap.get(fieldSetName);
            fieldSetMembers = constructFieldSetFieldList(fieldset);
        }

        if (fieldSetMembers.size() == 0) {
            throw new AuraHandledException('Field Set View Edit Component Error: Field set \'' + fieldSetName + '\' associated with object \'' + sObjectName + '\' could not be found. Please contact your admin to resolve this error.');
        }

        return fieldSetMembers;
    }

    private static List<FieldSetField> constructFieldSetFieldList(Schema.FieldSet fieldSet) {
        List<FieldSetField> fieldSetMemberList = new List<FieldSetField>();

        if (Test.isRunningTest() && mockFieldSetMemberList != null) {
            return mockFieldSetMemberList;
        } else if (fieldSet != null) {
            for (Schema.FieldSetMember fsm : fieldSet.getFields()) {
                if (fsm.getSObjectField().getDescribe().isAccessible()) {
                    fieldSetMemberList.add(new FieldSetField(fsm));
                }
            }
            return fieldSetMemberList;
        } else {
            return null;
        }
    }

    private static Map<String, FieldSetObject> initializeFieldSetObjects(String sObjectName, List<FieldSetField> fieldSetMembers) {
        Map<String, FieldSetObject> fieldSetObjects = new Map<String, FieldSetObject>();

        for (FieldSetField fsm : fieldSetMembers) {
            List<String> path = fsm.getFieldPath().split('\\.');
            String thisObjectName;

            if (path.size() == 1) {
                thisObjectName = sObjectName;
            } else if (path.size() > 1) {
                thisObjectName = (path[0].endsWith('__r') || path[0].endsWith('__c')) ? path[0].replace('__r', '__c') : path[0];
            }

            if (fieldSetObjects.containsKey(thisObjectName)) {
                FieldSetObject foundFSO = fieldSetObjects.get(thisObjectName);
                foundFSO.addField(fsm);
            } else {
                FieldSetObject thisFSO = new FieldSetObject(thisObjectName);
                thisFSO.addField(fsm);
                fieldSetObjects.put(thisObjectName, thisFSO);
            }
        }

        return fieldSetObjects;
    }

    private static List<SObject> getRelatedRecords(String recordId, String sObjectName, Map<String, FieldSetObject> fieldSetObjects) {
        Set<String> fields = new Set<String>{
                'Id'
        };
        for (FieldSetObject curFieldSetObject : fieldSetObjects.values()) {
            String apiString = curFieldSetObject.getObjectApiName();
            String searchString = curFieldSetObject.getObjectSearchName();
            String recordTypeId;

            if (apiString != sObjectName) {
                fields.add(searchString);
            }

            if (Schema.getGlobalDescribe().get(apiString) != null) {
                List<Schema.RecordTypeInfo> recordInfo = Schema.getGlobalDescribe().get(apiString).getDescribe().getRecordTypeInfos();
                if (recordInfo.size() == 1) {  // If only one, set Record Type Id to Master Record Type Id
                    recordTypeId = (String) recordInfo[0].getRecordTypeId();
                } else if (recordInfo.size() > 1) {  // If more than one, find specific Record Type Id for Object/Related Object
                    recordTypeId = 'Query';
                }
            }

            if (apiString == sObjectName && recordTypeId == 'Query') {
                fields.add('RecordTypeId');
            } else if (recordTypeId == 'Query') {
                fields.add(apiString + '.RecordTypeId');
            } else {
                FieldSetObject foundFSO = fieldSetObjects.get(apiString);
                foundFSO.setRecordTypeId(recordTypeId);
            }
        }

        String fieldsString = String.join(new List<String> (fields), ',');

        String strQuery = String.format('SELECT {0} FROM {1} WHERE Id = :recordId', new List<Object>{
                fieldsString, sObjectName
        });
        List<SObject> queryResult = new List<SObject>();
        try {
            queryResult = Database.query(strQuery);
        } catch (Exception e) {
            throw new AuraHandledException('Field Set View Edit Component Error: Problem with Field Set. Please contact your admin to resolve this error.');
        }
        return queryResult;
    }

    private static void getRelatedRecordIdsAndRecordTypes(String sObjectName, Map<String, FieldSetObject> fieldSetObjects, Map<String, Object> resultMap) {
        for (FieldSetObject curFieldSetObject : fieldSetObjects.values()) {
            if (curFieldSetObject.getRecordId() == null && curFieldSetObject.getObjectApiName() != sObjectName) {
                curFieldSetObject.setRecordId((String) resultMap.get(curFieldSetObject.getObjectSearchName()));
            } else if (curFieldSetObject.getRecordId() == null && curFieldSetObject.getObjectApiName() == sObjectName) {
                curFieldSetObject.setRecordId((String) resultMap.get('Id'));
            }

            if (curFieldSetObject.getRecordTypeId() == null && curFieldSetObject.getObjectApiName() != sObjectName) {
                curFieldSetObject.setRecordTypeId((String) resultMap.get(curFieldSetObject.getObjectApiName() + '.RecordTypeId'));
            } else if (curFieldSetObject.getRecordTypeId() == null && curFieldSetObject.getObjectApiName() == sObjectName) {
                curFieldSetObject.setRecordTypeId((String) resultMap.get('RecordTypeId'));
            }
        }
    }

    /***
     * @description DTO for an entire field set of a given object
     */
    private class FieldSetObject {
        private String recordId, recordTypeId, objectApiName, objectSearchName, objectLabel;
        private List<FieldSetField> fieldItems = new List<FieldSetField>();

        public FieldSetObject(String objectName) {
            this.objectApiName = objectName;
            this.objectSearchName = objectName.endsWith('__r') || objectName.endsWith('__c') ? objectName.replace('__r', '__c') : objectName + 'Id';
            this.objectLabel = objectName.endsWith('__r') || objectName.endsWith('__c') ? objectName.replace('__r', '').replace('__c', '') : objectName;
        }

        public String getObjectApiName() {
            return this.objectApiName;
        }

        public String getObjectSearchName() {
            return this.objectSearchName;
        }

        public void setRecordId(String recordId) {
            this.recordId = recordId;
        }

        public String getRecordId() {
            return this.recordId;
        }

        public void setRecordTypeId(String recordTypeId) {
            this.recordTypeId = recordTypeId;
        }

        public String getRecordTypeId() {
            return this.recordTypeId;
        }

        public void addField(FieldSetField fieldSetMember) {
            this.fieldItems.add(fieldSetMember);
        }
    }


    /***
     * @description DTO for a field in the field set that includes all required information for the field
     */
    @TestVisible
    private class FieldSetField {
        Boolean dbRequired;
        String fieldPath;
        String label;
        String fieldApiName;
        Boolean required;
        Schema.DisplayType type;

        public FieldSetField(Schema.FieldSetMember fieldSetMember) {
            this.dbRequired = fieldSetMember.getDbRequired();
            this.fieldPath = fieldSetMember.getFieldPath();
            this.label = fieldSetMember.getLabel();
            this.fieldApiName = fieldSetMember.getSObjectField().getDescribe().getName();
            this.required = fieldSetMember.getRequired();
            this.type = fieldSetMember.getType();
        }

        //Testing Implementation
        public FieldSetField(SObjectField field, String fieldPath, Boolean dbRequired, Boolean required) {
            this.dbRequired = dbRequired;
            this.fieldPath = fieldPath;
            this.label = field.getDescribe().getLabel();
            this.required = required;
            this.type = field.getDescribe().getType();
        }

        public String getFieldPath() {
            return this.fieldPath;
        }
    }
}