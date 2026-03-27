import 'package:drift/drift.dart';

@DataClassName('DomainEventRecord')
class DomainEvents extends Table {
  TextColumn get eventId => text()();
  TextColumn get aggregateType => text()();
  TextColumn get aggregateId => text()();
  TextColumn get eventType => text()();
  TextColumn get payload => text()();
  DateTimeColumn get occurredAt => dateTime()();
  BoolColumn get dispatched => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {eventId};
}
