# Phase 0: Event Store Infrastructure — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Create the cross-cutting DDD infrastructure — `DomainEvent` base class, `EventBus` interface, `Money` value object, and a new `mollar_event_store` Drift-backed package — so all bounded contexts can use them.

**Architecture:** Three layers of event infrastructure land in two packages: `mollar_core` gets the pure domain abstractions (`DomainEvent`, `EventBus`) and the `Money` value object; a new `core/mollar_event_store` package gets the Drift-backed persistent storage. The `app/` `AppDatabase` gains the `DomainEvents` table.

**Tech Stack:** Dart 3.11, fpdart 1.1, drift 2.16, uuid, flutter_test, very_good_analysis

**Branch:** `refactor/event-store-infrastructure`

**Reference:** `DDD_RULES.md` Section 6 (Domain Events) and Section 3 (Value Objects)

---

## File Map

| Action | File | Responsibility |
|---|---|---|
| Create | `core/mollar_core/lib/src/events/domain_event.dart` | Abstract base class for all domain events |
| Create | `core/mollar_core/lib/src/events/event_bus.dart` | Abstract EventBus interface (publish, subscribe, replay) |
| Create | `core/mollar_core/lib/src/value_objects/money.dart` | Self-validating monetary value object |
| Modify | `core/mollar_core/lib/mollar_core.dart` | Export new files |
| Modify | `core/mollar_core/pubspec.yaml` | Add `uuid` dependency |
| Create | `core/mollar_core/test/events/domain_event_test.dart` | Test DomainEvent contract |
| Create | `core/mollar_core/test/value_objects/money_test.dart` | Test Money validation, arithmetic, equality |
| Create | `core/mollar_event_store/pubspec.yaml` | New package definition |
| Create | `core/mollar_event_store/lib/mollar_event_store.dart` | Barrel file |
| Create | `core/mollar_event_store/lib/src/event_store.dart` | Abstract EventStore interface |
| Create | `core/mollar_event_store/lib/src/stored_event.dart` | StoredEvent data class |
| Create | `core/mollar_event_store/lib/src/tables/domain_events_table.dart` | Drift table definition |
| Create | `core/mollar_event_store/lib/src/drift_event_store.dart` | Drift DAO implementing EventStore |
| Create | `core/mollar_event_store/lib/src/event_store_database.dart` | Feature-local DB for testing |
| Create | `core/mollar_event_store/test/drift_event_store_test.dart` | Integration tests with in-memory DB |
| Modify | `pubspec.yaml` (root) | Add `core/mollar_event_store` to workspace |
| Modify | `app/pubspec.yaml` | Add `mollar_event_store` dependency |
| Modify | `app/lib/src/database/app_database.dart` | Add `$DomainEventsTable` |

---

## Task 1: DomainEvent Base Class

**Files:**
- Create: `core/mollar_core/lib/src/events/domain_event.dart`
- Modify: `core/mollar_core/pubspec.yaml`
- Test: `core/mollar_core/test/events/domain_event_test.dart`

- [ ] **Step 1: Add `uuid` dependency to mollar_core**

In `core/mollar_core/pubspec.yaml`, add under `dependencies`:

```yaml
dependencies:
  fpdart: ^1.1.0
  freezed_annotation: ^3.0.0
  meta: ^1.9.0
  uuid: ^4.5.1
```

- [ ] **Step 2: Write the failing test for DomainEvent**

Create `core/mollar_core/test/events/domain_event_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';

/// Concrete test event to verify the abstract contract.
class TestEvent extends DomainEvent {
  TestEvent({required this.testData})
      : super(
          aggregateId: 'agg-123',
          aggregateType: 'TestAggregate',
        );

  final String testData;

  @override
  String get eventType => 'TestEvent';

  @override
  Map<String, dynamic> toPayload() => {'testData': testData};
}

void main() {
  group('DomainEvent', () {
    test('concrete event has auto-generated eventId', () {
      final event = TestEvent(testData: 'hello');
      expect(event.eventId, isNotEmpty);
      expect(event.eventId.length, 36); // UUID v4 format
    });

    test('concrete event records occurredAt as now', () {
      final before = DateTime.now();
      final event = TestEvent(testData: 'hello');
      final after = DateTime.now();

      expect(event.occurredAt.isAfter(before) || event.occurredAt == before,
          isTrue);
      expect(event.occurredAt.isBefore(after) || event.occurredAt == after,
          isTrue);
    });

    test('concrete event exposes aggregateId and aggregateType', () {
      final event = TestEvent(testData: 'hello');
      expect(event.aggregateId, 'agg-123');
      expect(event.aggregateType, 'TestAggregate');
    });

    test('concrete event serializes to payload', () {
      final event = TestEvent(testData: 'hello');
      expect(event.toPayload(), {'testData': 'hello'});
    });

    test('each event gets a unique eventId', () {
      final a = TestEvent(testData: 'a');
      final b = TestEvent(testData: 'b');
      expect(a.eventId, isNot(equals(b.eventId)));
    });
  });
}
```

- [ ] **Step 3: Run test to verify it fails**

Run: `cd core/mollar_core && flutter test test/events/domain_event_test.dart`
Expected: FAIL — `DomainEvent` not found in `mollar_core`

- [ ] **Step 4: Implement DomainEvent**

Create `core/mollar_core/lib/src/events/domain_event.dart`:

```dart
import 'package:uuid/uuid.dart';

/// Base class for all domain events in the Mollar TPV system.
///
/// A domain event captures something meaningful that happened in the domain.
/// Events are named in past tense (e.g., `ClientCreated`, `InvoiceIssued`).
///
/// Events are immutable and carry data (not entity references).
/// See DDD_RULES.md Section 6 for the full pattern.
abstract class DomainEvent {
  DomainEvent({
    required this.aggregateId,
    required this.aggregateType,
  })  : eventId = const Uuid().v4(),
        occurredAt = DateTime.now();

  /// Unique identifier for this event instance.
  final String eventId;

  /// ID of the aggregate that produced this event.
  final String aggregateId;

  /// Type name of the aggregate (e.g., 'Client', 'Invoice').
  final String aggregateType;

  /// When this event occurred in the domain.
  final DateTime occurredAt;

  /// Human-readable event type (e.g., 'ClientCreated').
  /// Subclasses must override.
  String get eventType;

  /// Serializable payload for persistence.
  /// Subclasses must override.
  Map<String, dynamic> toPayload();
}
```

- [ ] **Step 5: Run test to verify it passes**

Run: `cd core/mollar_core && flutter test test/events/domain_event_test.dart`
Expected: ALL PASS

- [ ] **Step 6: Commit**

```bash
git add core/mollar_core/lib/src/events/domain_event.dart core/mollar_core/test/events/domain_event_test.dart core/mollar_core/pubspec.yaml
git commit -m "feat(core): add DomainEvent base class with UUID and timestamp"
```

---

## Task 2: EventBus Interface

**Files:**
- Create: `core/mollar_core/lib/src/events/event_bus.dart`
- Modify: `core/mollar_core/lib/mollar_core.dart`

- [ ] **Step 1: Implement EventBus interface**

Create `core/mollar_core/lib/src/events/event_bus.dart`:

```dart
import 'package:mollar_core/src/events/domain_event.dart';

/// Reactive event bus for domain event pub/sub.
///
/// Implementations MUST persist events before broadcasting (see DDD_RULES.md
/// Section 6, Rule 1: "persist before dispatch").
///
/// Use cases call [publish] after successful mutations.
/// Subscribers use [on] to filter by event type.
abstract class EventBus {
  /// Persist the event to the event store, then broadcast to subscribers.
  /// Throws if persistence fails — the event is not broadcasted.
  Future<void> publish(DomainEvent event);

  /// Subscribe to a specific event type.
  ///
  /// Example:
  /// ```dart
  /// eventBus.on<ClientCreated>().listen((event) {
  ///   print('Client ${event.clientId} was created');
  /// });
  /// ```
  Stream<T> on<T extends DomainEvent>();

  /// All events regardless of type (useful for logging/debugging).
  Stream<DomainEvent> get allEvents;

  /// Replay events that were persisted but not dispatched (crash recovery).
  /// Call this during app startup after the database is ready.
  Future<void> replayUndispatched();
}
```

- [ ] **Step 2: Export new files from barrel**

Update `core/mollar_core/lib/mollar_core.dart` — add these two lines:

```dart
export 'src/events/domain_event.dart';
export 'src/events/event_bus.dart';
```

- [ ] **Step 3: Run analyze to verify compilation**

Run: `cd core/mollar_core && flutter analyze`
Expected: No issues found

- [ ] **Step 4: Commit**

```bash
git add core/mollar_core/lib/src/events/event_bus.dart core/mollar_core/lib/mollar_core.dart
git commit -m "feat(core): add EventBus interface for domain event pub/sub"
```

---

## Task 3: Money Value Object

**Files:**
- Create: `core/mollar_core/lib/src/value_objects/money.dart`
- Modify: `core/mollar_core/lib/mollar_core.dart`
- Test: `core/mollar_core/test/value_objects/money_test.dart`

- [ ] **Step 1: Write the failing test for Money**

Create `core/mollar_core/test/value_objects/money_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('Money.create', () {
    test('returns Right for zero', () {
      Money.create(0).fold(
        (_) => fail('Expected Right'),
        (money) => expect(money.value, 0.0),
      );
    });

    test('returns Right for positive amount', () {
      Money.create(19.99).fold(
        (_) => fail('Expected Right'),
        (money) => expect(money.value, 19.99),
      );
    });

    test('returns Left for negative amount', () {
      Money.create(-1.0).fold(
        (f) => expect(f.message, contains('negative')),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('Money.fromTrusted', () {
    test('creates Money from valid value', () {
      final money = Money.fromTrusted(25.50);
      expect(money.value, 25.50);
    });

    test('throws StateError for negative value', () {
      expect(() => Money.fromTrusted(-1.0), throwsStateError);
    });
  });

  group('Money.zero', () {
    test('has value 0.0', () {
      expect(Money.zero.value, 0.0);
    });
  });

  group('Money arithmetic', () {
    test('addition', () {
      final a = Money.fromTrusted(10.50);
      final b = Money.fromTrusted(5.25);
      expect((a + b).value, 15.75);
    });

    test('subtraction', () {
      final a = Money.fromTrusted(10.50);
      final b = Money.fromTrusted(5.25);
      expect((a - b).value, 5.25);
    });

    test('subtraction resulting in negative returns Money with negative value', () {
      // Subtraction is allowed to go negative (e.g., refund balance)
      final a = Money.fromTrusted(5.00);
      final b = Money.fromTrusted(10.00);
      expect((a - b).value, -5.00);
    });
  });

  group('Money comparison', () {
    test('greater than or equal', () {
      final a = Money.fromTrusted(10.00);
      final b = Money.fromTrusted(5.00);
      final c = Money.fromTrusted(10.00);
      expect(a >= b, isTrue);
      expect(a >= c, isTrue);
      expect(b >= a, isFalse);
    });
  });

  group('Money equality', () {
    test('same value amounts are equal', () {
      final a = Money.fromTrusted(10.50);
      final b = Money.fromTrusted(10.50);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('different value amounts are not equal', () {
      final a = Money.fromTrusted(10.50);
      final b = Money.fromTrusted(10.51);
      expect(a, isNot(equals(b)));
    });
  });

  group('Money formatting', () {
    test('toStringAsFixed returns 2 decimal places', () {
      expect(Money.fromTrusted(10.5).toFixedString(), '10.50');
      expect(Money.fromTrusted(10.0).toFixedString(), '10.00');
      expect(Money.fromTrusted(0.1).toFixedString(), '0.10');
    });

    test('toString includes currency', () {
      expect(Money.fromTrusted(10.50).toString(), '10.50 EUR');
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `cd core/mollar_core && flutter test test/value_objects/money_test.dart`
Expected: FAIL — `Money` not found

- [ ] **Step 3: Implement Money value object**

Create `core/mollar_core/lib/src/value_objects/money.dart`:

```dart
import 'package:fpdart/fpdart.dart';
import 'package:meta/meta.dart';
import 'package:mollar_core/src/failures/failure.dart';

/// A monetary amount in EUR.
///
/// Self-validating: [create] rejects negative amounts.
/// Immutable with value equality.
///
/// Android analogy: like a Kotlin `@JvmInline value class` wrapping Double,
/// but with validation at construction and operator overloads.
///
/// See DDD_RULES.md Section 3 for the value object pattern.
@immutable
final class Money {
  const Money._(this.value);

  /// The raw numeric amount (always non-negative when created via [create]).
  final double value;

  /// Zero amount — useful as fold initializer.
  static const Money zero = Money._(0.0);

  /// Smart constructor: validates non-negative.
  static Either<ValidationFailure, Money> create(double amount) {
    if (amount < 0) {
      return const Left(
        ValidationFailure('Amount cannot be negative'),
      );
    }
    return Right(Money._(amount));
  }

  /// Trusted constructor for DB reads or internal computation.
  /// Throws [StateError] if negative.
  static Money fromTrusted(double amount) {
    return create(amount).getOrElse(
      (f) => throw StateError(f.message),
    );
  }

  /// Addition.
  Money operator +(Money other) => Money._(value + other.value);

  /// Subtraction. Result may be negative (e.g., computing refund balance).
  Money operator -(Money other) => Money._(value - other.value);

  /// Greater than or equal comparison.
  bool operator >=(Money other) => value >= other.value;

  /// Canonical 2-decimal string (e.g., "10.50").
  /// Used in Verifactu hash input — DO NOT change the precision.
  String toFixedString() => value.toStringAsFixed(2);

  @override
  String toString() => '${toFixedString()} EUR';

  @override
  bool operator ==(Object other) => other is Money && value == other.value;

  @override
  int get hashCode => value.hashCode;
}
```

- [ ] **Step 4: Export Money from barrel**

Add to `core/mollar_core/lib/mollar_core.dart`:

```dart
export 'src/value_objects/money.dart';
```

- [ ] **Step 5: Run test to verify it passes**

Run: `cd core/mollar_core && flutter test test/value_objects/money_test.dart`
Expected: ALL PASS

- [ ] **Step 6: Run full mollar_core test suite**

Run: `cd core/mollar_core && flutter test`
Expected: ALL PASS (existing tests unaffected)

- [ ] **Step 7: Commit**

```bash
git add core/mollar_core/lib/src/value_objects/money.dart core/mollar_core/test/value_objects/money_test.dart core/mollar_core/lib/mollar_core.dart
git commit -m "feat(core): add Money value object with validation and arithmetic"
```

---

## Task 4: EventStore Package — Setup and Interface

**Files:**
- Create: `core/mollar_event_store/pubspec.yaml`
- Create: `core/mollar_event_store/lib/mollar_event_store.dart`
- Create: `core/mollar_event_store/lib/src/event_store.dart`
- Create: `core/mollar_event_store/lib/src/stored_event.dart`
- Modify: `pubspec.yaml` (root workspace)

- [ ] **Step 1: Create package pubspec.yaml**

Create `core/mollar_event_store/pubspec.yaml`:

```yaml
name: mollar_event_store
description: Drift-backed persistent domain event store for Mollar TPV
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  drift: ^2.16.0
  mollar_core:
    path: ../mollar_core

dev_dependencies:
  build_runner: any
  drift_dev: any
  flutter_test:
    sdk: flutter
  sqlite3_flutter_libs: ^0.5.20
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 2: Add to root workspace**

In the root `pubspec.yaml`, the `workspace` list uses glob `core/*` which already covers `core/mollar_event_store`. Verify by running:

Run: `melos bootstrap`
Expected: `mollar_event_store` appears in the resolved packages list

- [ ] **Step 3: Create StoredEvent data class**

Create `core/mollar_event_store/lib/src/stored_event.dart`:

```dart
import 'package:meta/meta.dart';

/// A domain event as stored in the persistent event store.
///
/// This is a plain data transfer object — not a domain event itself.
/// Used to return query results from [EventStore].
@immutable
class StoredEvent {
  const StoredEvent({
    required this.eventId,
    required this.aggregateType,
    required this.aggregateId,
    required this.eventType,
    required this.payload,
    required this.occurredAt,
    required this.dispatched,
  });

  final String eventId;
  final String aggregateType;
  final String aggregateId;
  final String eventType;

  /// JSON-encoded event payload.
  final String payload;

  final DateTime occurredAt;

  /// Whether this event has been dispatched to in-memory subscribers.
  final bool dispatched;
}
```

- [ ] **Step 4: Create EventStore interface**

Create `core/mollar_event_store/lib/src/event_store.dart`:

```dart
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_event_store/src/stored_event.dart';

/// Persistent storage for domain events.
///
/// Implementations must write events durably (Drift/SQLite) so they
/// survive app crashes. See DDD_RULES.md Section 6, Layer 2.
abstract class EventStore {
  /// Persist a domain event. Must be called BEFORE in-memory dispatch.
  Future<void> persist(DomainEvent event);

  /// Retrieve all events for a given aggregate (audit trail).
  Future<List<StoredEvent>> getByAggregate(String aggregateId);

  /// Retrieve events that were persisted but not yet dispatched
  /// (crash recovery on app restart).
  Future<List<StoredEvent>> getUndispatched();

  /// Mark an event as successfully dispatched to subscribers.
  Future<void> markDispatched(String eventId);

  /// Retrieve all events of a given type (analytics/reporting).
  Future<List<StoredEvent>> getByType(String eventType);
}
```

- [ ] **Step 5: Create barrel file**

Create `core/mollar_event_store/lib/mollar_event_store.dart`:

```dart
library;

export 'src/event_store.dart';
export 'src/stored_event.dart';
export 'src/tables/domain_events_table.dart';
```

Note: we'll add the Drift DAO export after it's created in Task 5.

- [ ] **Step 6: Commit**

```bash
git add core/mollar_event_store/
git commit -m "feat(event-store): add package with EventStore interface and StoredEvent"
```

---

## Task 5: EventStore Package — Drift Table and DAO

**Files:**
- Create: `core/mollar_event_store/lib/src/tables/domain_events_table.dart`
- Create: `core/mollar_event_store/lib/src/drift_event_store.dart`
- Create: `core/mollar_event_store/lib/src/event_store_database.dart`
- Modify: `core/mollar_event_store/lib/mollar_event_store.dart`
- Test: `core/mollar_event_store/test/drift_event_store_test.dart`

- [ ] **Step 1: Create Drift table definition**

Create `core/mollar_event_store/lib/src/tables/domain_events_table.dart`:

```dart
import 'package:drift/drift.dart';

/// Drift table for persistent domain event storage.
///
/// One row per domain event. The `dispatched` flag enables crash recovery:
/// on app restart, undispatched events are replayed to subscribers.
@DataClassName('DomainEventRecord')
class DomainEvents extends Table {
  TextColumn get eventId => text()();
  TextColumn get aggregateType => text()();
  TextColumn get aggregateId => text()();
  TextColumn get eventType => text()();

  /// JSON-encoded payload from [DomainEvent.toPayload()].
  TextColumn get payload => text()();

  DateTimeColumn get occurredAt => dateTime()();

  /// False until the event has been broadcast to in-memory subscribers.
  BoolColumn get dispatched =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {eventId};
}
```

- [ ] **Step 2: Write the failing test for DriftEventStore**

Create `core/mollar_event_store/test/drift_event_store_test.dart`:

```dart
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
```

- [ ] **Step 3: Run test to verify it fails**

Run: `cd core/mollar_event_store && flutter test test/drift_event_store_test.dart`
Expected: FAIL — `DriftEventStore` and `EventStoreDatabase` not found

- [ ] **Step 4: Implement DriftEventStore DAO**

Create `core/mollar_event_store/lib/src/drift_event_store.dart`:

```dart
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_event_store/src/event_store.dart';
import 'package:mollar_event_store/src/stored_event.dart';
import 'package:mollar_event_store/src/tables/domain_events_table.dart';

part 'drift_event_store.g.dart';

/// Drift DAO implementing [EventStore] for persistent event storage.
@DriftAccessor(tables: [DomainEvents])
class DriftEventStore extends DatabaseAccessor<GeneratedDatabase>
    with _$DriftEventStoreMixin
    implements EventStore {
  DriftEventStore(super.attachedDatabase);

  @override
  Future<void> persist(DomainEvent event) async {
    await into(domainEvents).insert(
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
    final query = select(domainEvents)
      ..where((t) => t.aggregateId.equals(aggregateId))
      ..orderBy([(t) => OrderingTerm.asc(t.occurredAt)]);
    final rows = await query.get();
    return rows.map(_toStoredEvent).toList();
  }

  @override
  Future<List<StoredEvent>> getUndispatched() async {
    final query = select(domainEvents)
      ..where((t) => t.dispatched.equals(false))
      ..orderBy([(t) => OrderingTerm.asc(t.occurredAt)]);
    final rows = await query.get();
    return rows.map(_toStoredEvent).toList();
  }

  @override
  Future<void> markDispatched(String eventId) async {
    await (update(domainEvents)..where((t) => t.eventId.equals(eventId)))
        .write(const DomainEventsCompanion(dispatched: Value(true)));
  }

  @override
  Future<List<StoredEvent>> getByType(String eventType) async {
    final query = select(domainEvents)
      ..where((t) => t.eventType.equals(eventType))
      ..orderBy([(t) => OrderingTerm.asc(t.occurredAt)]);
    final rows = await query.get();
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
```

- [ ] **Step 5: Create feature-local database for testing**

Create `core/mollar_event_store/lib/src/event_store_database.dart`:

```dart
import 'package:drift/drift.dart';
import 'package:mollar_event_store/src/tables/domain_events_table.dart';

part 'event_store_database.g.dart';

/// Feature-local database for testing the event store in isolation.
///
/// In production, the [DomainEvents] table is composed into AppDatabase.
/// This database exists solely for `NativeDatabase.memory()` tests.
@DriftDatabase(tables: [DomainEvents])
class EventStoreDatabase extends _$EventStoreDatabase {
  EventStoreDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
```

- [ ] **Step 6: Update barrel file**

Update `core/mollar_event_store/lib/mollar_event_store.dart`:

```dart
library;

export 'src/drift_event_store.dart';
export 'src/event_store.dart';
export 'src/event_store_database.dart';
export 'src/stored_event.dart';
export 'src/tables/domain_events_table.dart';
```

- [ ] **Step 7: Run code generation**

Run: `cd core/mollar_event_store && dart run build_runner build --delete-conflicting-outputs`
Expected: Generates `drift_event_store.g.dart` and `event_store_database.g.dart`

- [ ] **Step 8: Run test to verify it passes**

Run: `cd core/mollar_event_store && flutter test test/drift_event_store_test.dart`
Expected: ALL PASS

- [ ] **Step 9: Commit**

```bash
git add core/mollar_event_store/
git commit -m "feat(event-store): add DriftEventStore DAO with Drift table and tests"
```

---

## Task 6: Wire DomainEvents Table into AppDatabase

**Files:**
- Modify: `app/pubspec.yaml`
- Modify: `app/lib/src/database/app_database.dart`

- [ ] **Step 1: Add mollar_event_store dependency to app**

In `app/pubspec.yaml`, add under `dependencies`:

```yaml
  mollar_event_store:
    path: ../core/mollar_event_store
```

- [ ] **Step 2: Add DomainEvents table to AppDatabase**

In `app/lib/src/database/app_database.dart`, add the import:

```dart
import 'package:mollar_event_store/mollar_event_store.dart';
```

Add the table instance alongside the other tables (after the Settings tables comment):

```dart
  // --- Domain Events ---
  late final $DomainEventsTable domainEvents = $DomainEventsTable(this);
```

Add `domainEvents` to `allSchemaEntities`:

```dart
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        categories,
        products,
        clients,
        invoices,
        invoiceLineItems,
        invoiceTaxBreakdowns,
        invoiceCounters,
        invoiceHashes,
        invoicePayments,
        businessConfigs,
        domainEvents,
      ];
```

Bump schema version:

```dart
  @override
  int get schemaVersion => 4;
```

- [ ] **Step 3: Run analyze across entire workspace**

Run: `melos run analyze`
Expected: No issues found

- [ ] **Step 4: Run all tests**

Run: `melos run test`
Expected: ALL PASS

- [ ] **Step 5: Commit**

```bash
git add app/pubspec.yaml app/lib/src/database/app_database.dart
git commit -m "feat(app): wire DomainEvents table into AppDatabase (schema v4)"
```

---

## Verification

After all tasks are complete, run the full CI gate:

- [ ] `melos run analyze` — zero issues
- [ ] `melos run test` — all green
- [ ] Verify new files exist:
  - `core/mollar_core/lib/src/events/domain_event.dart`
  - `core/mollar_core/lib/src/events/event_bus.dart`
  - `core/mollar_core/lib/src/value_objects/money.dart`
  - `core/mollar_event_store/` package (6 source files + tests)
- [ ] Verify `DomainEvents` table appears in `AppDatabase.allSchemaEntities`
