import 'package:drift/drift.dart';
import 'package:mollar_event_store/src/tables/domain_events_table.dart';

part 'event_store_database.g.dart';

@DriftDatabase(tables: [DomainEvents])
class EventStoreDatabase extends _$EventStoreDatabase {
  EventStoreDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
