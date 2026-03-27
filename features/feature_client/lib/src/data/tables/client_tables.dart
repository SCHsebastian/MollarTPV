import 'package:drift/drift.dart';

/// Drift table for persisting clients (customers).
///
/// Clients are referenced by invoices to identify the buyer.
/// Address fields are optional as a client may be anonymous (consumidor final).
@DataClassName('ClientRecord')
class Clients extends Table {
  TextColumn get id => text()();
  TextColumn get nif => text()();
  TextColumn get name => text()();
  TextColumn get email => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get street => text().nullable()();
  TextColumn get postalCode => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get province => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();

  @override
  Set<Column> get primaryKey => {id};
}
