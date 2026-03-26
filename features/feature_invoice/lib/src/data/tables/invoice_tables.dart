import 'package:drift/drift.dart';

/// Drift table for persisting invoices.
@DataClassName('InvoiceRecord')
class Invoices extends Table {
  TextColumn get id => text()();
  TextColumn get seriesPrefix => text()();
  IntColumn get sequentialNumber => integer()();
  TextColumn get invoiceType => text()(); // "f1" or "f2"
  TextColumn get clientId => text().nullable()();
  RealColumn get totalAmount => real()();
  RealColumn get totalTax => real()();
  DateTimeColumn get issuedAt => dateTime()();
  DateTimeColumn get generatedAt => dateTime()();
  TextColumn get rectifiedInvoiceId => text().nullable()();
  // "sustitution" or "diferencias"
  TextColumn get correctionMethod => text().nullable()();
  // "issued", "paid", "annulled", "corrected"
  TextColumn get status => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Drift table for persisting invoice line items.
@DataClassName('LineItemRecord')
class InvoiceLineItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get invoiceId => text().references(Invoices, #id)();
  TextColumn get description => text()();
  IntColumn get quantity => integer()();
  RealColumn get unitPrice => real()();
  TextColumn get ivaType => text()();
  TextColumn get productId => text().nullable()();
  IntColumn get parentLineIndex => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();
}

/// Drift table for persisting tax breakdowns per IVA rate per invoice.
@DataClassName('TaxBreakdownRecord')
class InvoiceTaxBreakdowns extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get invoiceId => text().references(Invoices, #id)();
  TextColumn get ivaType => text()();
  RealColumn get tipoImpositivo => real()();
  RealColumn get baseImponible => real()();
  RealColumn get cuotaIva => real()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();
}

/// Drift table for atomic invoice counter per series prefix.
@DataClassName('InvoiceCounterRecord')
class InvoiceCounters extends Table {
  TextColumn get seriesPrefix => text()();
  IntColumn get lastNumber => integer()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();

  @override
  Set<Column> get primaryKey => {seriesPrefix};
}

/// Drift table for persisting SHA-256 hash chain records.
///
/// Stores the exact NIF and generatedAt ISO string used for hash computation
/// so that verification can recompute hashes without ambiguity.
@DataClassName('InvoiceHashRecord')
class InvoiceHashes extends Table {
  TextColumn get invoiceId => text().references(Invoices, #id)();
  TextColumn get seriesPrefix => text()();
  IntColumn get sequenceNumber => integer()();
  TextColumn get nif => text()();
  TextColumn get generatedAtIso => text()();
  TextColumn get previousHash => text().nullable()();
  TextColumn get currentHash => text()();
  DateTimeColumn get computedAt => dateTime()();
  // "alta" or "anulacion"
  TextColumn get recordType =>
      text().withDefault(const Constant('alta'))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();

  @override
  Set<Column> get primaryKey => {seriesPrefix, sequenceNumber};
}

/// Drift table for persisting payment entries per invoice.
@DataClassName('PaymentRecord')
class InvoicePayments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get invoiceId => text().references(Invoices, #id)();
  TextColumn get method => text()(); // "cash" or "card"
  RealColumn get amount => real()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();
}

/// Drift table for queuing AEAT XML submissions.
///
/// Each issued invoice generates an XML payload that must be submitted
/// to AEAT. This table tracks the submission lifecycle:
/// pending → sent → acknowledged (success) or rejected/failed (error).
@DataClassName('PendingSubmissionRecord')
class PendingSubmissions extends Table {
  TextColumn get id => text()();
  TextColumn get invoiceId => text().references(Invoices, #id)();
  TextColumn get xmlContent => text()();
  // "pending", "sent", "failed", "acknowledged", "rejected"
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  TextColumn get aeatCsv => text().nullable()();
  TextColumn get errorCode => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
