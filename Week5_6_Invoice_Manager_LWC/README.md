# Week 5–6: Invoice Manager LWC

## User need
Users need a focused way to search, create, and update Invoice records without navigating through several standard record pages.

## Data model expected
This project reuses the Week 3–4 data model:
- `Invoice__c` custom object
- `Invoice__c.Name` as a Text record name (not Auto Number)
- `Amount__c` Currency
- `Status__c` Picklist: Draft, Sent, Paid, Cancelled
- `Account__c` optional Lookup(Account)

If your API names or picklist values differ, update the Apex and LWC source before deployment.

## Files
- `InvoiceManagerController.cls`: secure server-side search and save methods.
- `InvoiceManagerControllerTest.cls`: Apex tests for search, create, and update.
- `invoiceManager.html`: UI and loading/empty/error/form states.
- `invoiceManager.js`: wire data, search, save, refresh and toast behavior.
- `invoiceManager.js-meta.xml`: exposes the component on App, Home and Record pages.
- `Invoice_Manager_User.permissionset-meta.xml`: example access permission set.

## Deploy with Salesforce CLI
1. Authenticate: `sf org login web --alias week56 --instance-url https://login.salesforce.com`
2. Deploy: `sf project deploy start --source-dir force-app --target-org week56`
3. Run tests: `sf apex run test --class-names InvoiceManagerControllerTest --result-format human --code-coverage --target-org week56`
4. Open Setup → Lightning App Builder, edit an App Page or Home Page, drag **Invoice Manager** onto the page, Save, then Activate.
5. Assign the `Invoice Manager User` permission set to a permitted test user.

## Developer Console alternative
Create/save the Apex classes in Developer Console. For the LWC bundle, use VS Code with Salesforce Extension Pack / Salesforce CLI; Developer Console does not provide a supported LWC bundle editor workflow.

## Demonstrating the required states
- Loading: open the page and capture while records are loading (spinner may appear briefly; use a slow network only if needed, never fake the screenshot).
- Empty: search for a unique string that does not exist, e.g. `NO-MATCH-999`.
- Error: use a test user without Invoice object read access and capture the clear access message. Also test missing field access if relevant.
- Success: search existing invoices, create a record, refresh and confirm it persists; edit and confirm again.
- Restricted user: create/choose a user with no Invoice__c Read/Create/Edit access, then use Login As if your org edition/admin permissions support it. Record the actual behavior.

## Important security note
The Apex class uses `with sharing`, checks object/field access for the search, and uses user-mode SOQL/DML. Verify behavior in your org and review the code against your org's API version and security policies. The example permission set grants access to Invoice__c fields; Account lookup visibility still depends on Account permissions.

## Reusability improvements
For reuse across objects, move object/field API names and status options into configuration, use a generic child-record selector or separate Apex service, support pagination, and use Custom Labels for messages. Add field-level validation and a proper Account lookup experience if the component grows.
