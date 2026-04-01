import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_event_store/mollar_event_store.dart';

/// Factory that reconstructs a typed [DomainEvent] from a [StoredEvent].
typedef DomainEventFactory = DomainEvent Function(StoredEvent storedEvent);

/// Concrete [EventDeserializer] backed by a map of event-type → factory.
///
/// Follows the Microsoft Event Registry pattern: each bounded context
/// registers its own event factories via [register]. New events are added
/// by registering a new factory — no existing code is modified (OCP).
class EventDeserializerRegistry implements EventDeserializer {
  final _factories = <String, DomainEventFactory>{};

  /// Register a factory for [eventType].
  ///
  /// Throws [StateError] if the same event type is registered twice,
  /// catching misconfiguration at startup rather than at runtime.
  void register(String eventType, DomainEventFactory factory) {
    if (_factories.containsKey(eventType)) {
      throw StateError('Duplicate event factory for "$eventType"');
    }
    _factories[eventType] = factory;
  }

  @override
  DomainEvent? deserialize(StoredEvent storedEvent) {
    final factory = _factories[storedEvent.eventType];
    return factory?.call(storedEvent);
  }
}
