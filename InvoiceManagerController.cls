public with sharing class InvoiceManagerController {
    @AuraEnabled(cacheable=true)
    public static List<Invoice__c> searchInvoices(String searchKey) {
        if (!Schema.sObjectType.Invoice__c.isAccessible()) {
            throw new AuraHandledException('You do not have permission to view Invoice records. Please contact your Salesforce administrator.');
        }
        if (!Schema.sObjectType.Invoice__c.fields.Name.isAccessible() ||
            !Schema.sObjectType.Invoice__c.fields.Amount__c.isAccessible() ||
            !Schema.sObjectType.Invoice__c.fields.Status__c.isAccessible() ||
            !Schema.sObjectType.Invoice__c.fields.Account__c.isAccessible()) {
            throw new AuraHandledException('You do not have access to one or more Invoice fields required by this component.');
        }

        String key = String.isBlank(searchKey) ? '%' : '%' + searchKey.trim() + '%';
        try {
            return [
                SELECT Id, Name, Amount__c, Status__c, Account__c, Account__r.Name,
                       CreatedDate
                FROM Invoice__c
                WHERE Name LIKE :key
                WITH USER_MODE
                ORDER BY CreatedDate DESC
                LIMIT 100
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Unable to load invoices. Check your object, field, and record access, then try again.');
        }
    }

    @AuraEnabled
    public static Id saveInvoice(Id invoiceId, String invoiceName, Decimal amount,
                                  String status, Id accountId) {
        try {
            if (!Schema.sObjectType.Invoice__c.isCreateable() && invoiceId == null) {
                throw new AuraHandledException('You do not have permission to create Invoice records.');
            }
            if (invoiceId != null && !Schema.sObjectType.Invoice__c.isUpdateable()) {
                throw new AuraHandledException('You do not have permission to update Invoice records.');
            }
            Boolean fieldsAllowed;
            if (invoiceId == null) {
                fieldsAllowed = Schema.sObjectType.Invoice__c.fields.Name.isCreateable() &&
                    Schema.sObjectType.Invoice__c.fields.Amount__c.isCreateable() &&
                    Schema.sObjectType.Invoice__c.fields.Status__c.isCreateable() &&
                    Schema.sObjectType.Invoice__c.fields.Account__c.isCreateable();
            } else {
                fieldsAllowed = Schema.sObjectType.Invoice__c.fields.Name.isUpdateable() &&
                    Schema.sObjectType.Invoice__c.fields.Amount__c.isUpdateable() &&
                    Schema.sObjectType.Invoice__c.fields.Status__c.isUpdateable() &&
                    Schema.sObjectType.Invoice__c.fields.Account__c.isUpdateable();
            }
            if (!fieldsAllowed) {
                throw new AuraHandledException('You do not have permission to edit all fields required by this form.');
            }

            Invoice__c invoiceRecord = new Invoice__c(
                Name = invoiceName,
                Amount__c = amount,
                Status__c = status,
                Account__c = accountId
            );
            if (invoiceId != null) invoiceRecord.Id = invoiceId;

            if (invoiceId == null) {
                insert as user invoiceRecord;
            } else {
                update as user invoiceRecord;
            }
            return invoiceRecord.Id;
        } catch (AuraHandledException e) {
            throw e;
        } catch (DmlException e) {
            throw new AuraHandledException('Save failed. Check required fields, validation rules, and your record access.');
        } catch (Exception e) {
            throw new AuraHandledException('An unexpected error occurred while saving the Invoice.');
        }
    }
}