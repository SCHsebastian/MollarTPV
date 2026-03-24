// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_dao.dart';

// ignore_for_file: type=lint
mixin _$InvoiceDaoMixin on DatabaseAccessor<GeneratedDatabase> {
  $InvoicesTable get invoices => attachedDatabase.invoices;
  $InvoiceLineItemsTable get invoiceLineItems =>
      attachedDatabase.invoiceLineItems;
  $InvoiceTaxBreakdownsTable get invoiceTaxBreakdowns =>
      attachedDatabase.invoiceTaxBreakdowns;
  $InvoiceCountersTable get invoiceCounters => attachedDatabase.invoiceCounters;
  $InvoiceHashesTable get invoiceHashes => attachedDatabase.invoiceHashes;
  InvoiceDaoManager get managers => InvoiceDaoManager(this);
}

class InvoiceDaoManager {
  final _$InvoiceDaoMixin _db;
  InvoiceDaoManager(this._db);
  $$InvoicesTableTableManager get invoices =>
      $$InvoicesTableTableManager(_db.attachedDatabase, _db.invoices);
  $$InvoiceLineItemsTableTableManager get invoiceLineItems =>
      $$InvoiceLineItemsTableTableManager(
        _db.attachedDatabase,
        _db.invoiceLineItems,
      );
  $$InvoiceTaxBreakdownsTableTableManager get invoiceTaxBreakdowns =>
      $$InvoiceTaxBreakdownsTableTableManager(
        _db.attachedDatabase,
        _db.invoiceTaxBreakdowns,
      );
  $$InvoiceCountersTableTableManager get invoiceCounters =>
      $$InvoiceCountersTableTableManager(
        _db.attachedDatabase,
        _db.invoiceCounters,
      );
  $$InvoiceHashesTableTableManager get invoiceHashes =>
      $$InvoiceHashesTableTableManager(_db.attachedDatabase, _db.invoiceHashes);
}
