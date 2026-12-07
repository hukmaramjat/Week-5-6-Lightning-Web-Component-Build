import { LightningElement, wire } from 'lwc';
import searchInvoices from '@salesforce/apex/InvoiceManagerController.searchInvoices';
import saveInvoice from '@salesforce/apex/InvoiceManagerController.saveInvoice';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const COLUMNS_STATUS = [
    { label: 'Draft', value: 'Draft' },
    { label: 'Sent', value: 'Sent' },
    { label: 'Paid', value: 'Paid' },
    { label: 'Cancelled', value: 'Cancelled' }
];

export default class InvoiceManager extends LightningElement {
    searchKey = '';
    invoices = [];
    wiredResult;
    isLoading = true;
    errorMessage = '';
    showForm = false;
    isSaving = false;
    formError = '';
    editingId;
    formName = '';
    formAmount;
    formStatus = 'Draft';
    formAccountId;

    @wire(searchInvoices, { searchKey: '$searchKey' })
    wiredInvoices(result) {
        this.wiredResult = result;
        this.isLoading = false;
        if (result.data) {
            this.errorMessage = '';
            this.invoices = result.data.map(row => ({
                ...row,
                AccountName: row.Account__r ? row.Account__r.Name : '—'
            }));
        } else if (result.error) {
            this.invoices = [];
            this.errorMessage = this.reduceError(result.error);
        }
    }

    get hasInvoices() {
        return !this.isLoading && !this.errorMessage && this.invoices.length > 0;
    }
    get showEmpty() {
        return !this.isLoading && !this.errorMessage && this.invoices.length === 0;
    }
    get statusOptions() {
        return COLUMNS_STATUS;
    }
    get formTitle() {
        return this.editingId ? 'Update Invoice' : 'Create Invoice';
    }

    handleSearch(event) {
        this.isLoading = true;
        this.searchKey = event.target.value;
    }

    openNewForm() {
        this.resetForm();
        this.showForm = true;
    }

    editInvoice(event) {
        const selected = this.invoices.find(item => item.Id === event.currentTarget.dataset.id);
        if (!selected) return;
        this.editingId = selected.Id;
        this.formName = selected.Name;
        this.formAmount = selected.Amount__c;
        this.formStatus = selected.Status__c;
        this.formAccountId = selected.Account__c;
        this.formError = '';
        this.showForm = true;
    }

    handleFieldChange(event) {
        const field = event.target.dataset.field;
        if (field === 'name') this.formName = event.target.value;
        if (field === 'amount') this.formAmount = event.target.value;
        if (field === 'status') this.formStatus = event.detail.value;
    }

    handleAccountChange(event) {
        this.formAccountId = event.detail.recordId;
    }

    async saveRecord() {
        const inputs = [...this.template.querySelectorAll('lightning-input, lightning-combobox')];
        if (!inputs.reduce((valid, input) => {
            input.reportValidity();
            return valid && input.checkValidity();
        }, true)) return;

        this.isSaving = true;
        this.formError = '';
        try {
            await saveInvoice({
                invoiceId: this.editingId,
                invoiceName: this.formName,
                amount: Number(this.formAmount),
                status: this.formStatus,
                accountId: this.formAccountId || null
            });
            this.dispatchEvent(new ShowToastEvent({
                title: 'Success',
                message: 'Invoice saved successfully.',
                variant: 'success'
            }));
            this.showForm = false;
            this.resetForm();
            await refreshApex(this.wiredResult);
        } catch (error) {
            this.formError = this.reduceError(error);
        } finally {
            this.isSaving = false;
        }
    }

    closeForm() {
        this.showForm = false;
        this.resetForm();
    }

    resetForm() {
        this.editingId = null;
        this.formName = '';
        this.formAmount = null;
        this.formStatus = 'Draft';
        this.formAccountId = null;
        this.formError = '';
    }

    reduceError(error) {
        if (Array.isArray(error?.body)) return error.body.map(item => item.message).join(', ');
        return error?.body?.message || error?.message || 'Something went wrong. Please try again.';
    }
}