public with sharing class AccountService {

    public static List<Account> getActiveCustomerAccounts() {
        return [
            SELECT Id, Name, Type
            FROM Account
            WHERE Type = 'Customer'
        ];
    }

    public static void updateAccountType(Id accountId, String newType) {
        if (accountId == null || String.isBlank(newType)) {
            throw new IllegalArgumentException('Invalid input');
        }

        Account acc = [
            SELECT Id, Type
            FROM Account
            WHERE Id = :accountId
            LIMIT 1
        ];

        acc.Type = newType;
        update acc;
    }
}
