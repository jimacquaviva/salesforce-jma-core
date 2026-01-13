//Silverline - Coltin Lappin-Lux - 9/6/19

@IsTest
private class FieldSetViewEditTest {
    private static void addMockFieldSetMember(SObjectField mockField, String fieldPath, Boolean dbRequired, Boolean required) {
        FieldSetViewEditDTO.mockFieldSetMemberList.add(new FieldSetViewEditDTO.FieldSetField(mockField, fieldPath, dbRequired, required));
    }

    @IsTest
    static void FieldSetParentWrong() {
        Account testAccount = new Account(Name = 'testAccount', Industry = 'Quality Assurance');
        insert(testAccount);
        Account testAccountResults = [SELECT Id FROM Account LIMIT 1];

        SObjectField field = Account.Name.getDescribe().getSobjectField();
        addMockFieldSetMember(field, 'Account.Name', false, false);
        SObjectField fieldTwo = Account.Id.getDescribe().getSobjectField();
        addMockFieldSetMember(fieldTwo, 'Account.Id', false, false);

        String results = FieldSetViewEditController.getFieldsGroupedBySObject(testAccountResults.Id, 'MOCKED', 'Account');
        JSONParser r = JSON.createParser(results);
        Id resultId;
        while (r.nextToken() != null) {
            if (r.getCurrentName() == 'recordId') {
                r.nextToken();
                resultId = r.getIdValue();
            }
        }
        System.assertEquals(testAccountResults.Id, resultId, 'Something went wrong');
    }

    @IsTest
    static void FieldSetParent() {
        Account testAccount = new Account(Name = 'testAccount', Industry = 'Quality Assurance');
        insert(testAccount);
        Account testAccountResults = [SELECT Id FROM Account LIMIT 1];

        Contact testContact = new Contact(LastName = 'testContact');
        testContact.AccountId = testAccountResults.Id;
        insert(testContact);

        //update(testContact);
        Contact testContactResults = [SELECT Id FROM Contact LIMIT 1];

        SObjectField field = Account.Name.getDescribe().getSobjectField();
        addMockFieldSetMember(field, 'Account.Name', false, false);

        String results = FieldSetViewEditController.getFieldsGroupedBySObjectOnRelated(testContactResults.Id, 'MOCKED', 'Contact', 'AccountId');
        JSONParser r = JSON.createParser(results);
        Id resultId;
        while (r.nextToken() != null) {
            if (r.getCurrentName() == 'recordId') {
                r.nextToken();
                resultId = r.getIdValue();
            }
        }
        System.assertEquals(testAccountResults.Id, resultId, 'Something went wrong');
    }

    @IsTest
    static void FieldSetNameEmpty() {
        Account testAccount = new Account(Name = 'testAccount', Industry = 'Quality Assurance');
        insert(testAccount);
        Account testAccountResults = [SELECT Id FROM Account LIMIT 1];

        SObjectField field = Account.Name.getDescribe().getSobjectField();
        addMockFieldSetMember(field, 'Account.Name', false, false);

        try {
            String results = FieldSetViewEditController.getFieldsGroupedBySObject(testAccountResults.Id, '', 'Account');
            System.assert(false);
        } catch (Exception e) {
            System.assert(true);
        }
    }

    @IsTest
    static void FieldSetNull() {
        Account testAccount = new Account(Name = 'testAccount', Industry = 'Quality Assurance');
        insert(testAccount);
        Account testAccountResults = [SELECT Id FROM Account LIMIT 1];
        try {
            String results = FieldSetViewEditController.getFieldsGroupedBySObject(testAccountResults.Id, 'NOTHING', 'Account');
            System.assert(false);
        } catch (Exception e) {
            System.assert(true);
        }
    }

    @IsTest
    static void FieldSetParentTwo() {
        Account testAccount = new Account(Name = 'testAccount', Industry = 'Quality Assurance');
        insert(testAccount);
        Account testAccountResults = [SELECT Id FROM Account LIMIT 1];

        Contact testContact = new Contact(LastName = 'testContact');
        testContact.AccountId = testAccountResults.Id;
        insert(testContact);

        //update(testContact);
        Contact testContactResults = [SELECT Id FROM Contact LIMIT 1];

        SObjectField field = Account.Name.getDescribe().getSobjectField();
        addMockFieldSetMember(field, 'Account.Name', false, false);

        String results = FieldSetViewEditController.getFieldsGroupedBySObject(testContactResults.Id, 'MOCKED', 'Contact');
        JSONParser r = JSON.createParser(results);
        Id resultId;
        while (r.nextToken() != null) {
            if (r.getCurrentName() == 'recordId') {
                r.nextToken();
                resultId = r.getIdValue();
            }
        }
        System.assertEquals(testAccountResults.Id, resultId, 'Something went wrong');
    }
}