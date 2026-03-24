// GENERATED CODE - DO NOT MODIFY BY HAND
// Hand-maintained: uses dynamic casts for GeneratedDatabase compatibility.

part of 'invoice_dao.dart';

// ignore_for_file: type=lint
mixin _$InvoiceDaoMixin on DatabaseAccessor<GeneratedDatabase> {
  // ignore: avoid_dynamic_calls
  $InvoicesTable get invoices =>
      (attachedDatabase as dynamic).invoices as $InvoicesTable;
  // ignore: avoid_dynamic_calls
  $InvoiceLineItemsTable get invoiceLineItems =>
      (attachedDatabase as dynamic).invoiceLineItems as $InvoiceLineItemsTable;
  // ignore: avoid_dynamic_calls
  $InvoiceTaxBreakdownsTable get invoiceTaxBreakdowns =>
      (attachedDatabase as dynamic).invoiceTaxBreakdowns
          as $InvoiceTaxBreakdownsTable;
  // ignore: avoid_dynamic_calls
  $InvoiceCountersTable get invoiceCounters =>
      (attachedDatabase as dynamic).invoiceCounters as $InvoiceCountersTable;
  // ignore: avoid_dynamic_calls
  $InvoiceHashesTable get invoiceHashes =>
      (attachedDatabase as dynamic).invoiceHashes as $InvoiceHashesTable;
}
