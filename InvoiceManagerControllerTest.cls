@IsTest
private class InvoiceManagerControllerTest {
    @TestSetup
    static void setupData() {
        Account acc = new Account(Name = 'LWC Test Account');
        insert acc;
        insert new List<Invoice__c>{
            new Invoice__c(Name = 'INV-1001', Amount__c = 1500, Status__c = 'Paid', Account__c = acc.Id),
            new Invoice__c(Name = 'INV-1002', Amount__c = 2500, Status__c = 'Draft', Account__c = acc.Id)
        };
    }

    @IsTest
    static void searchReturnsMatchingInvoices() {
        Test.startTest();
        List<Invoice__c> results = InvoiceManagerController.searchInvoices('1001');
        Test.stopTest();
        System.assertEquals(1, results.size());
        System.assertEquals('INV-1001', results[0].Name);
    }

    @IsTest
    static void searchReturnsAllForBlankKey() {
        List<Invoice__c> results = InvoiceManagerController.searchInvoices('');
        System.assertEquals(2, results.size());
    }

    @IsTest
    static void createInvoice() {
        Account acc = [SELECT Id FROM Account WHERE Name = 'LWC Test Account' LIMIT 1];
        Test.startTest();
        Id createdId = InvoiceManagerController.saveInvoice(
            null, 'INV-1003', 3000, 'Sent', acc.Id
        );
        Test.stopTest();
        Invoice__c saved = [SELECT Name, Amount__c, Status__c, Account__c FROM Invoice__c WHERE Id = :createdId];
        System.assertEquals('INV-1003', saved.Name);
        System.assertEquals(3000, saved.Amount__c);
        System.assertEquals('Sent', saved.Status__c);
        System.assertEquals(acc.Id, saved.Account__c);
    }

    @IsTest
    static void updateInvoice() {
        Invoice__c existing = [SELECT Id FROM Invoice__c WHERE Name = 'INV-1001' LIMIT 1];
        Test.startTest();
        InvoiceManagerController.saveInvoice(existing.Id, 'INV-1001-UPDATED', 1750, 'Paid', null);
        Test.stopTest();
        Invoice__c changed = [SELECT Name, Amount__c FROM Invoice__c WHERE Id = :existing.Id];
        System.assertEquals('INV-1001-UPDATED', changed.Name);
        System.assertEquals(1750, changed.Amount__c);
    }
}