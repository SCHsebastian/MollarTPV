import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_event_store/src/stored_event.dart';

abstract class EventStore {
  Future<void> persist(DomainEvent event);
  Future<List<StoredEvent>> getByAggregate(String aggregateId);
  Future<List<StoredEvent>> getUndispatched();
  Future<void> markDispatched(String eventId);
  Future<List<StoredEvent>> getByType(String eventType);
}
