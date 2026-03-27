import 'package:drift/drift.dart';

/// Drift table for persisting product categories.
@DataClassName('CategoryRecord')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get color => integer()();
  TextColumn get imagePath => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Drift table for persisting products.
@DataClassName('ProductRecord')
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get ticketName => text()();
  RealColumn get pvp => real()();
  TextColumn get ivaType => text()();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get imagePath => text().nullable()();
  TextColumn get barcode => text().nullable().unique()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Drift table for persisting category complements (add-ons).
@DataClassName('ComplementRecord')
class Complements extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get ticketName => text()();
  RealColumn get price => real()();
  TextColumn get categoryId => text().references(Categories, #id)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();

  @override
  Set<Column> get primaryKey => {id};
}
