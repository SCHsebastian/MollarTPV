import 'package:drift/drift.dart';

/// Drift table for persisting invoices.
///
/// Uses [DataClassName] to avoid naming conflicts with the domain entity.
@DataClassName('InvoiceRecord')
class Invoices extends Table {
  TextColumn get id => text()();
  DateTimeColumn get issuedAt => dateTime()();
  TextColumn get status => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Drift table for persisting invoice line items.
///
/// Each line item belongs to an invoice via [invoiceId].
@DataClassName('LineItemRecord')
class InvoiceLineItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get invoiceId => text().references(Invoices, #id)();
  TextColumn get description => text()();
  IntColumn get quantity => integer()();
  RealColumn get unitPrice => real()();
  TextColumn get ivaType => text()();
  TextColumn get productId => text().nullable()();
}
