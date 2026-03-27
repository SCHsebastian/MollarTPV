import 'package:drift/drift.dart';

/// Drift table for persisting the business configuration (empresa emisora).
///
/// There is typically a single row, but the table supports multiple configs
/// to allow future multi-business or multi-installation scenarios.
@DataClassName('BusinessConfigRecord')
class BusinessConfigs extends Table {
  TextColumn get id => text()();
  TextColumn get nif => text()();
  TextColumn get nombreRazon => text()();
  TextColumn get nombreComercial => text().nullable()();
  TextColumn get street => text()();
  TextColumn get postalCode => text()();
  TextColumn get city => text()();
  TextColumn get province => text()();
  TextColumn get countryCode => text().withDefault(const Constant('ES'))();
  TextColumn get invoiceSeriesPrefix => text()();
  TextColumn get installationNumber => text()();
  TextColumn get softwareId => text()();
  TextColumn get softwareVersion => text()();
  TextColumn get softwareName =>
      text().withDefault(const Constant('Mollar TPV'))();
  TextColumn get networkId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();

  @override
  Set<Column> get primaryKey => {id};
}
