import 'dart:async';

import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_event_store/mollar_event_store.dart';

/// Production [EventBus] that persists events before dispatching.
///
/// Implements the Outbox pattern:
/// 1. Persist event to [EventStore] (durable write)
/// 2. Broadcast through in-memory [StreamController]
/// 3. Mark event as dispatched in [EventStore]
///
/// Guarantees **at-least-once delivery**: if step 3 fails after
/// broadcasting, the event will be replayed on next startup.
/// Subscribers should be idempotent.
///
/// On startup, [replayUndispatched] recovers events that were persisted
/// but not dispatched (e.g. after an app crash between steps 1 and 3).
/// Events are deserialized back to typed [DomainEvent]s via
/// [EventDeserializer] so subscribers receive the same types as live events.
class PersistentEventBus implements EventBus {
  PersistentEventBus({
    required EventStore eventStore,
    required EventDeserializer eventDeserializer,
  })  : _eventStore = eventStore,
        _eventDeserializer = eventDeserializer;

  final EventStore _eventStore;
  final EventDeserializer _eventDeserializer;
  final _controller = StreamController<DomainEvent>.broadcast();

  @override
  Future<void> publish(DomainEvent event) async {
    await _eventStore.persist(event);
    _controller.add(event);
    await _eventStore.markDispatched(event.eventId);
  }

  @override
  Stream<T> on<T extends DomainEvent>() =>
      _controller.stream.where((e) => e is T).cast<T>();

  @override
  Stream<DomainEvent> get allEvents => _controller.stream;

  @override
  Future<void> replayUndispatched() async {
    final storedEvents = await _eventStore.getUndispatched();
    for (final stored in storedEvents) {
      try {
        final event = _eventDeserializer.deserialize(stored);
        if (event != null) {
          _controller.add(event);
        }
        await _eventStore.markDispatched(stored.eventId);
      } on Object catch (e, s) {
        AppLogger.instance.error(
          'Failed to replay event ${stored.eventId} '
          '(${stored.eventType}): $e',
          tag: 'PersistentEventBus',
          stack: s,
        );
      }
    }
  }

  /// Closes the internal broadcast stream.
  void dispose() {
    _controller.close();
  }
}
