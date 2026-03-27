import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_event_store/mollar_event_store.dart';
import 'package:mollar_event_store/src/drift_event_store.dart';
import 'package:mollar_event_store/src/event_store_database.dart';

class _TestEvent extends DomainEvent {
  _TestEvent({required this.data})
      : super(aggregateId: 'agg-1', aggregateType: 'Test');

  final String data;

  @override
  String get eventType => 'TestEvent';

  @override
  Map<String, dynamic> toPayload() => {'data': data};
}

void main() {
  late EventStoreDatabase db;
  late DriftEventStore store;

  setUp(() {
    db = EventStoreDatabase(NativeDatabase.memory());
    store = DriftEventStore(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('DriftEventStore', () {
    test('persist stores event and marks as undispatched', () async {
      final event = _TestEvent(data: 'hello');
      await store.persist(event);

      final results = await store.getByAggregate('agg-1');
      expect(results, hasLength(1));
      expect(results.first.eventId, event.eventId);
      expect(results.first.eventType, 'TestEvent');
      expect(results.first.payload, '{"data":"hello"}');
      expect(results.first.dispatched, isFalse);
    });

    test('getUndispatched returns only undispatched events', () async {
      final event1 = _TestEvent(data: 'one');
      final event2 = _TestEvent(data: 'two');
      await store.persist(event1);
      await store.persist(event2);
      await store.markDispatched(event1.eventId);

      final undispatched = await store.getUndispatched();
      expect(undispatched, hasLength(1));
      expect(undispatched.first.eventId, event2.eventId);
    });

    test('markDispatched updates the dispatched flag', () async {
      final event = _TestEvent(data: 'hello');
      await store.persist(event);
      await store.markDispatched(event.eventId);

      final results = await store.getByAggregate('agg-1');
      expect(results.first.dispatched, isTrue);
    });

    test('getByType returns events of specific type', () async {
      final event = _TestEvent(data: 'hello');
      await store.persist(event);

      final results = await store.getByType('TestEvent');
      expect(results, hasLength(1));
      expect(results.first.eventType, 'TestEvent');

      final noResults = await store.getByType('NonExistent');
      expect(noResults, isEmpty);
    });

    test('getByAggregate returns empty list for unknown aggregate', () async {
      final results = await store.getByAggregate('unknown');
      expect(results, isEmpty);
    });
  });
}
