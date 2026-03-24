// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_dao.dart';

// ignore_for_file: type=lint
mixin _$InvoiceDaoMixin on DatabaseAccessor<InvoiceDatabase> {
  $InvoicesTable get invoices => attachedDatabase.invoices;
  $InvoiceLineItemsTable get invoiceLineItems =>
      attachedDatabase.invoiceLineItems;
  $InvoiceTaxBreakdownsTable get invoiceTaxBreakdowns =>
      attachedDatabase.invoiceTaxBreakdowns;
  $InvoiceCountersTable get invoiceCounters => attachedDatabase.invoiceCounters;
  $InvoiceHashesTable get invoiceHashes => attachedDatabase.invoiceHashes;
}
