import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_event_store/src/event_store.dart';
import 'package:mollar_event_store/src/stored_event.dart';
import 'package:mollar_event_store/src/event_store_database.dart';
import 'package:mollar_event_store/src/tables/domain_events_table.dart';

class DriftEventStore implements EventStore {
  DriftEventStore(this._db);

  final GeneratedDatabase _db;

  late final $DomainEventsTable _domainEvents = $DomainEventsTable(_db);

  @override
  Future<void> persist(DomainEvent event) async {
    await _db.into(_domainEvents).insert(
          DomainEventsCompanion.insert(
            eventId: event.eventId,
            aggregateType: event.aggregateType,
            aggregateId: event.aggregateId,
            eventType: event.eventType,
            payload: jsonEncode(event.toPayload()),
            occurredAt: event.occurredAt,
          ),
        );
  }

  @override
  Future<List<StoredEvent>> getByAggregate(String aggregateId) async {
    final rows = await (_db.select(_domainEvents)
          ..where((t) => t.aggregateId.equals(aggregateId))
          ..orderBy([(t) => OrderingTerm.asc(t.occurredAt)]))
        .get();
    return rows.map(_toStoredEvent).toList();
  }

  @override
  Future<List<StoredEvent>> getUndispatched() async {
    final rows = await (_db.select(_domainEvents)
          ..where((t) => t.dispatched.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.occurredAt)]))
        .get();
    return rows.map(_toStoredEvent).toList();
  }

  @override
  Future<void> markDispatched(String eventId) async {
    await (_db.update(_domainEvents)
          ..where((t) => t.eventId.equals(eventId)))
        .write(const DomainEventsCompanion(dispatched: Value(true)));
  }

  @override
  Future<List<StoredEvent>> getByType(String eventType) async {
    final rows = await (_db.select(_domainEvents)
          ..where((t) => t.eventType.equals(eventType))
          ..orderBy([(t) => OrderingTerm.asc(t.occurredAt)]))
        .get();
    return rows.map(_toStoredEvent).toList();
  }

  StoredEvent _toStoredEvent(DomainEventRecord row) => StoredEvent(
        eventId: row.eventId,
        aggregateType: row.aggregateType,
        aggregateId: row.aggregateId,
        eventType: row.eventType,
        payload: row.payload,
        occurredAt: row.occurredAt,
        dispatched: row.dispatched,
      );
}
