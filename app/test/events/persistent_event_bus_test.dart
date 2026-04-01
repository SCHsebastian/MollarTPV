import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_event_store/mollar_event_store.dart';
import 'package:mollar_tpv/src/events/event_deserializer_registry.dart';
import 'package:mollar_tpv/src/events/persistent_event_bus.dart';

// ---------------------------------------------------------------------------
// Test helpers
// ---------------------------------------------------------------------------

class _TestEvent extends DomainEvent {
  _TestEvent({required this.data})
      : super(aggregateId: 'agg-1', aggregateType: 'Test');

  _TestEvent.reconstruct({
    required super.eventId,
    required super.aggregateId,
    required super.aggregateType,
    required super.occurredAt,
    required this.data,
  }) : super.reconstruct();

  final String data;

  @override
  String get eventType => 'TestEvent';

  @override
  Map<String, dynamic> toPayload() => {'data': data};
}

class _OtherEvent extends DomainEvent {
  _OtherEvent() : super(aggregateId: 'agg-2', aggregateType: 'Other');

  @override
  String get eventType => 'OtherEvent';

  @override
  Map<String, dynamic> toPayload() => {};
}

EventDeserializerRegistry _buildRegistry() {
  final registry = EventDeserializerRegistry()
    ..register('TestEvent', (stored) {
      final p = jsonDecode(stored.payload) as Map<String, dynamic>;
      return _TestEvent.reconstruct(
        eventId: stored.eventId,
        aggregateId: stored.aggregateId,
        aggregateType: stored.aggregateType,
        occurredAt: stored.occurredAt,
        data: p['data'] as String,
      );
    });
  return registry;
}

void main() {
  late EventStoreDatabase db;
  late DriftEventStore store;
  late EventDeserializerRegistry registry;
  late PersistentEventBus bus;

  setUp(() {
    db = EventStoreDatabase(NativeDatabase.memory());
    store = DriftEventStore(db);
    registry = _buildRegistry();
    bus = PersistentEventBus(
      eventStore: store,
      eventDeserializer: registry,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('PersistentEventBus', () {
    group('publish', () {
      test('persists the event to the store', () async {
        final event = _TestEvent(data: 'hello');
        await bus.publish(event);

        final stored = await store.getByAggregate('agg-1');
        expect(stored, hasLength(1));
        expect(stored.first.eventId, event.eventId);
        expect(stored.first.payload, '{"data":"hello"}');
      });

      test('marks the event as dispatched after broadcasting', () async {
        final event = _TestEvent(data: 'hello');
        await bus.publish(event);

        final undispatched = await store.getUndispatched();
        expect(undispatched, isEmpty);
      });

      test('broadcasts the event to allEvents subscribers', () async {
        final received = <DomainEvent>[];
        bus.allEvents.listen(received.add);

        final event = _TestEvent(data: 'hello');
        await bus.publish(event);

        // Give the stream time to deliver
        await Future<void>.delayed(Duration.zero);
        expect(received, hasLength(1));
        expect(received.first, same(event));
      });

      test('broadcasts the event to typed on<T> subscribers', () async {
        final testEvents = <_TestEvent>[];
        final otherEvents = <_OtherEvent>[];
        bus.on<_TestEvent>().listen(testEvents.add);
        bus.on<_OtherEvent>().listen(otherEvents.add);

        await bus.publish(_TestEvent(data: 'hello'));
        await bus.publish(_OtherEvent());

        await Future<void>.delayed(Duration.zero);
        expect(testEvents, hasLength(1));
        expect(testEvents.first.data, 'hello');
        expect(otherEvents, hasLength(1));
      });
    });

    group('replayUndispatched', () {
      test('replays events that were persisted but not dispatched', () async {
        // Simulate a crash: persist directly to the store without dispatching.
        final event = _TestEvent(data: 'crash-recovery');
        await store.persist(event);

        // Subscribe BEFORE replay
        final replayed = <DomainEvent>[];
        bus.allEvents.listen(replayed.add);

        await bus.replayUndispatched();

        await Future<void>.delayed(Duration.zero);
        expect(replayed, hasLength(1));

        final replayedEvent = replayed.first as _TestEvent;
        expect(replayedEvent.data, 'crash-recovery');
        expect(replayedEvent.eventId, event.eventId);
        expect(replayedEvent.aggregateId, event.aggregateId);
        // Drift stores DateTime with second precision (truncates sub-seconds).
        expect(
          replayedEvent.occurredAt.millisecondsSinceEpoch ~/ 1000,
          event.occurredAt.millisecondsSinceEpoch ~/ 1000,
        );
      });

      test('marks all replayed events as dispatched', () async {
        await store.persist(_TestEvent(data: 'one'));
        await store.persist(_TestEvent(data: 'two'));

        await bus.replayUndispatched();

        final undispatched = await store.getUndispatched();
        expect(undispatched, isEmpty);
      });

      test(
        'marks unknown events as dispatched without broadcasting',
        () async {
          // Insert a stored event whose type is NOT in the registry.
          final unknownEvent = _OtherEvent();
          await store.persist(unknownEvent);

          final replayed = <DomainEvent>[];
          bus.allEvents.listen(replayed.add);

          await bus.replayUndispatched();
          await Future<void>.delayed(Duration.zero);

          // Not broadcast (no deserializer for OtherEvent)
          expect(replayed, isEmpty);
          // But still marked dispatched — no stuck events
          final undispatched = await store.getUndispatched();
          expect(undispatched, isEmpty);
        },
      );

      test('preserves chronological order during replay', () async {
        final first = _TestEvent(data: 'first');
        final second = _TestEvent(data: 'second');
        await store.persist(first);
        // Small delay to ensure different occurredAt values
        await store.persist(second);

        final replayed = <_TestEvent>[];
        bus.on<_TestEvent>().listen(replayed.add);

        await bus.replayUndispatched();
        await Future<void>.delayed(Duration.zero);

        expect(replayed, hasLength(2));
        expect(replayed[0].data, 'first');
        expect(replayed[1].data, 'second');
      });

      test('does nothing when no undispatched events exist', () async {
        final event = _TestEvent(data: 'already-dispatched');
        await store.persist(event);
        await store.markDispatched(event.eventId);

        final replayed = <DomainEvent>[];
        bus.allEvents.listen(replayed.add);

        await bus.replayUndispatched();
        await Future<void>.delayed(Duration.zero);

        expect(replayed, isEmpty);
      });
    });

    group('on<T>', () {
      test('filters events by exact type', () async {
        final testEvents = <_TestEvent>[];
        bus.on<_TestEvent>().listen(testEvents.add);

        await bus.publish(_TestEvent(data: 'yes'));
        await bus.publish(_OtherEvent());

        await Future<void>.delayed(Duration.zero);
        expect(testEvents, hasLength(1));
      });
    });
  });

  group('EventDeserializerRegistry', () {
    test('throws StateError on duplicate registration', () {
      final reg = EventDeserializerRegistry()
        ..register('Foo', (_) => _TestEvent(data: 'x'));

      expect(
        () => reg.register('Foo', (_) => _TestEvent(data: 'y')),
        throwsStateError,
      );
    });

    test('returns null for unknown event type', () {
      final reg = EventDeserializerRegistry();

      final result = reg.deserialize(
        StoredEvent(
          eventId: 'e1',
          aggregateType: 'X',
          aggregateId: 'a1',
          eventType: 'Unknown',
          payload: '{}',
          occurredAt: DateTime(2024),
          dispatched: false,
        ),
      );
      expect(result, isNull);
    });
  });
}
