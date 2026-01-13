/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an org are executed whenever Apex code is deployed
 * to a production org to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production org. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the org size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@IsTest
private class AccountServiceTest {

    /* =====================================================
       Test Data Factory
       ===================================================== */
    private static Account createAccount(String name, String type) {
        Account acc = new Account(
            Name = name,
            Type = type
        );
        insert acc;
        return acc;
    }

    /* =====================================================
       Shared Test Setup
       ===================================================== */
    @TestSetup
    static void setupData() {
        createAccount('Customer A', 'Customer');
        createAccount('Customer B', 'Customer');
        createAccount('Prospect A', 'Prospect');
    }

    /* =====================================================
       Positive Test: Query Method
       ===================================================== */
    @IsTest
    static void testGetActiveCustomerAccounts() {
        Test.startTest();
        List<Account> results = AccountService.getActiveCustomerAccounts();
        Test.stopTest();

        System.assertEquals(
            2,
            results.size(),
            'Only Customer accounts should be returned'
        );

        for (Account acc : results) {
            System.assertEquals('Customer', acc.Type, 'Account Type should be Customer');
        }
    }

    /* =====================================================
       Positive Test: Update Method
       ===================================================== */
    @IsTest
    static void testUpdateAccountType_Success() {
        Account acc = [
            SELECT Id, Type
            FROM Account
            WHERE Name = 'Prospect A'
            LIMIT 1
        ];

        Test.startTest();
        AccountService.updateAccountType(acc.Id, 'Customer');
        Test.stopTest();

        Account updated = [
            SELECT Type
            FROM Account
            WHERE Id = :acc.Id
        ];

        System.assertEquals('Customer', updated.Type, 'Account Type should be updated to Customer');
    }

    /* =====================================================
       Negative Test: Validation / Exception
       ===================================================== */
    @IsTest
    static void testUpdateAccountType_invalidInput() {
        Boolean exceptionThrown = false;

        Test.startTest();
        try {
            AccountService.updateAccountType(null, null);
        } catch (IllegalArgumentException ex) {
            exceptionThrown = true;
            System.assertEquals('Invalid input', ex.getMessage(), 'Exception message should match');
        }
        Test.stopTest();

        System.assert(
            exceptionThrown,
            'Exception should be thrown for invalid input'
        );
    }
}
