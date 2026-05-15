# Event-Replicated Backend Integration — Design Spec

**Date:** 2026-04-29
**Status:** Draft — pending review

## Revision History

| Date | Change | Findings addressed |
| --- | --- | --- |
| 2026-04-29 | Initial draft | — |
| 2026-04-29 | Drop `DriftTransaction tx` parameter on `EventHandler.apply`; transactions propagate via Dart Zones (matches existing project pattern in `invoice_dao.dart`). Remove dispatcher's `_currentTx` field. | F-001 (CRITICAL) |
| 2026-04-29 | Introduce `SyncCoordinator` as the sole entry point for `tick`, `drain`, and `bootstrap`. Serializes all sync writes via `package:synchronized` `Lock`; coalesces concurrent trigger requests. | F-003 (CRITICAL) |

---

## 1. Problem Statement

MollarTPV is being joined to an existing internal backend that owns Verifactu compliance, AEAT submission, and master data (catalog, clients, business config). Going forward, MollarTPV becomes a tablet-resident POS UI that:

- Receives a stream of domain events from the backend and projects them into its local Drift database
- Generates its own events for sales (cashier confirms ticket → tablet emits a sale event) and ships them back to the backend
- Operates fully offline against its local DB; sync happens in the background, never inline with reads

The integration is **event-replicated**, not REST-CRUD. The backend acts as the system of record and event log; the tablet is a projection.

This spec defines the integration architecture, the new packages and infrastructure required, and how existing MollarTPV components are repurposed (or left dormant) under this model.

**Out of scope for this spec:** deleting any existing code. Per explicit user direction, all current packages and features remain. Where a component becomes dormant, it is documented; pruning is deferred to a future cleanup.

---

## 2. Goals & Non-Goals

### Goals

1. Tablet renders catalog, clients, business config, and invoice history entirely from the local Drift cache — zero per-feature network calls during normal use.
2. Backend events flow into the tablet via a polling consumer; each event is applied to local tables by a typed handler in a single transaction with the cursor advance.
3. Sales generated on the tablet are durably queued in a local outbox and POSTed to the backend with idempotency keys; the backend's response (an `InvoiceIssued` event with Verifactu hash + QR) is applied through the same dispatcher.
4. First-time tablet setup pulls a full snapshot rather than replaying the entire event stream from event 0.
5. Sync is crash-safe, replay-safe, and idempotent — applying the same event twice produces the same DB state.
6. Verifactu legal data (hash chain, QR payload) is owned by the backend and merely *received* and persisted by the tablet.
7. **Single sync-writer invariant**: at most one sync operation (`tick`, `drain`, or `bootstrap`) may write to projection tables, the cursor, or the outbox at any given moment. All entry points funnel through `SyncCoordinator`. Concurrent trigger requests are coalesced, not interleaved.

### Non-Goals

1. Reshaping the backend's API contract — the backend is internal but treated as fixed input.
2. Multi-device peer-to-peer sync. The backend is the sole source of truth; there is no hub/terminal LAN-sync.
3. Local computation of Verifactu hashes for legal purposes. Existing hash logic in `mollar_invoice_domain` is repurposed as a *verifier* (defense-in-depth) only.
4. Deleting `mollar_sync` hub-and-spoke code, `mollar_event_store`, device enrollment hub/terminal flow, or any other existing package. Leaving dormant code is intentional.
5. Push transport (WebSocket / SSE). Polling is the v1 transport; push is a P2 enhancement.

---

## 3. Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│  MollarTPV (Flutter, tablet)                             │
│  ┌───────────────────────────────────────────────────┐   │
│  │  Features (UI + BLoC)                              │   │
│  │  feature_pos · feature_catalog · feature_client    │   │
│  │  feature_invoice · feature_settings                │   │
│  └───────────────────┬───────────────────────────────┘   │
│                      │ reads only (local cache)          │
│                      ▼                                    │
│  ┌───────────────────────────────────────────────────┐   │
│  │  Repositories (existing)                           │   │
│  │  ProductRepository · ClientRepository · …          │   │
│  └───────────────────┬───────────────────────────────┘   │
│                      ▼                                    │
│  ┌───────────────────────────────────────────────────┐   │
│  │  Local Drift SQLite (AppDatabase)                  │   │
│  │  - cache tables (Products, Clients, BusinessConfig)│   │
│  │  - sync state (SyncCursor, AppliedEvents)          │   │
│  │  - outbox (OutboxEvents)                           │   │
│  └───────────────────────────────────────────────────┘   │
│                      ▲                                    │
│                      │ writes (event-driven)              │
│  ┌───────────────────┴───────────────────────────────┐   │
│  │  Sync Layer (mollar_sync, repurposed)              │   │
│  │  SyncCoordinator  (mutex — single writer)          │   │
│  │    ├─ EventConsumer                                │   │
│  │    ├─ OutboxDispatcher                             │   │
│  │    ├─ BootstrapService                             │   │
│  │    └─ EventDispatcher (transaction-scoped, shared) │   │
│  └───────────────────┬───────────────────────────────┘   │
│                      │                                    │
│  ┌───────────────────▼───────────────────────────────┐   │
│  │  libraries/mollar_pos_api (NEW)                    │   │
│  │  EventStreamApi · SnapshotApi · OutboxApi · AuthApi│   │
│  └───────────────────┬───────────────────────────────┘   │
└──────────────────────┼───────────────────────────────────┘
                       │ HTTPS
                       ▼
        ┌──────────────────────────────────┐
        │  Internal Backend                 │
        │  - Event log (GET /events)        │
        │  - Snapshot (GET /snapshot)       │
        │  - Event ingest (POST /events)    │
        │  - Auth (POST /auth/...)          │
        │  - Verifactu / AEAT               │
        └──────────────────────────────────┘
```

### Data flow — read path

UI requests products → `ProductRepository` queries local Drift `Products` table → returns. **No network call.** Cache freshness is maintained by the background `EventConsumer` applying `ProductCreated` / `ProductUpdated` / `ProductDeleted` events as they arrive.

### Data flow — write path (sale)

Cashier confirms cart → use case constructs `SaleCreated` event with client-generated `idempotencyKey` and client `issuedAt` timestamp → inserts a row in `OutboxEvents` (Drift) → returns to UI immediately (UI shows "ticket queued"). Background `OutboxDispatcher` picks up the row, POSTs to backend. Backend returns the canonical `InvoiceIssued` event (with Verifactu hash + QR) inline; that event is dispatched to its handler, which writes hash/QR into local `InvoiceHashes` and `Invoices`. Outbox row is marked `acked`.

### Data flow — first-time setup (bootstrap)

User logs in → tablet has no `SyncCursor` → `BootstrapService` calls `GET /snapshot` → snapshot returned with all current entity rows + a `lastEventId` cursor → entire snapshot is applied in a single Drift transaction → cursor is persisted → control hands off to `EventConsumer`.

---

## 4. Ubiquitous Language — Sync Context

Add the following table to `DDD_RULES.md` under a new **Sync Context** heading:

| Domain Term | Code Name | Definition |
| --- | --- | --- |
| Evento de dominio | `DomainEvent` | A fact about something that happened (existing — `mollar_core`) |
| Flujo de eventos | `EventStream` | The ordered sequence of events served by the backend |
| Cursor de sincronización | `SyncCursor` | Pointer to the last-applied event in the stream (per-tablet) |
| Instantánea | `Snapshot` | Full DB state at a point in time, used for initial bootstrap |
| Bandeja de salida | `OutboxEvent` | A locally-generated event durably queued for delivery to the backend |
| Clave de idempotencia | `IdempotencyKey` | Client-generated UUID guaranteeing safe retry of an outbox event |
| Manejador de evento | `EventHandler` | `(event) → Future<void>` that mutates local DB inside the active Drift transaction (Zone-propagated); must be idempotent |
| Despachador | `EventDispatcher` | Registry routing events to their handlers; called only from within an open transaction |
| Consumidor | `EventConsumer` | Worker that polls the backend's event stream; invoked exclusively by `SyncCoordinator` |
| Coordinador de sincronización | `SyncCoordinator` | Sole entry point for `tick`/`drain`/`bootstrap`. Holds a `Lock` (mutex) so at most one sync operation writes at a time; coalesces concurrent trigger requests |
| Replay | replay | Re-applying events from a known cursor (e.g., after re-bootstrap) |

---

## 5. New Package: `libraries/mollar_pos_api`

This is the anti-corruption layer. Features and repositories never see HTTP, DTOs, or Dio. They see Dart-typed methods returning `Either<Failure, T>` over domain types.

### 5.1 Package Layout

```
libraries/mollar_pos_api/
├── lib/
│   ├── mollar_pos_api.dart           # barrel
│   └── src/
│       ├── api/
│       │   ├── event_stream_api.dart
│       │   ├── snapshot_api.dart
│       │   ├── outbox_api.dart
│       │   └── auth_api.dart
│       ├── dto/
│       │   ├── event_envelope_dto.dart
│       │   ├── snapshot_dto.dart
│       │   └── ... (one per wire type)
│       ├── mapping/
│       │   └── event_dto_to_domain.dart
│       ├── client/
│       │   ├── pos_api_client.dart   # Dio wrapper, base URL, interceptors
│       │   └── auth_interceptor.dart # attach token, handle 401 refresh
│       └── failures/
│           └── http_failure_mapping.dart
└── pubspec.yaml
```

### 5.2 Public API surface

```dart
// One method per backend endpoint, returning Either<Failure, T> over domain types
abstract class EventStreamApi {
  Future<Either<Failure, EventStreamPage>> fetchSince(SyncCursor cursor, {int limit = 200});
}

abstract class SnapshotApi {
  Future<Either<Failure, BootstrapSnapshot>> fetch();
}

abstract class OutboxApi {
  Future<Either<Failure, List<DomainEvent>>> publish(
    List<OutboxEnvelope> envelopes,
  );
}

abstract class AuthApi {
  Future<Either<Failure, AuthSession>> login(String username, String password);
  Future<Either<Failure, AuthSession>> refresh(String refreshToken);
}
```

`EventStreamPage`, `BootstrapSnapshot`, and `OutboxEnvelope` are domain-typed records (not DTOs). DTOs are an internal implementation detail of `mollar_pos_api`; nothing outside the package imports them.

### 5.3 Dependency rules

- `mollar_pos_api` depends on `mollar_core`, `mollar_*_domain` packages (to know domain event types), `libraries/mollar_network` (Dio), and `dio`.
- `mollar_pos_api` does **not** depend on any feature, on `mollar_sync`, or on `mollar_event_store`.
- Feature repositories depend on `mollar_pos_api`'s abstractions (`EventStreamApi`, `OutboxApi`, etc.) — never on Dio directly.

### 5.4 Failure mapping

The Dio interceptor + a small `HttpFailureMapping` translate transport-level errors into the existing `Failure` sealed class:

| HTTP / network condition | Maps to |
| --- | --- |
| 401 | `AuthFailure` (after refresh-and-retry already failed) |
| 4xx with validation body | `ValidationFailure(field, code)` |
| 4xx without body | `ServerFailure.client(reason)` |
| 5xx | `ServerFailure.server(reason)` — retryable by callers |
| Connection timeout / no network | `ServerFailure.network()` — retryable |
| Parse error / unexpected schema | `ServerFailure.contract(reason)` — non-retryable, log loudly |

---

## 6. Event Replication Layer (`mollar_sync`, repurposed)

The existing `mollar_sync` package's `DeltaBuilder` is repurposed; `MergeStrategy`, `HubElector`, and the LAN sync server/client are left dormant (no writes, no usage, no maintenance — kept compiling).

### 6.1 New components inside `mollar_sync`

```
core/mollar_sync/lib/src/
├── coordinator/
│   ├── sync_coordinator.dart       # sole entry point: tick / drain / bootstrap (mutex)
│   └── sync_trigger.dart           # enum: periodic | foreground | manual | outboxNudge | boot
├── consumer/
│   ├── event_consumer.dart         # the polling worker (invoked only by coordinator)
│   ├── consumer_scheduler.dart     # Timer.periodic + foreground triggers → coordinator
│   └── consumer_state.dart         # idle | running | backoff | halted
├── dispatcher/
│   ├── event_dispatcher.dart       # Map<EventType, EventHandler>
│   └── event_handler.dart          # abstract EventHandler<E extends DomainEvent>
├── outbox/
│   ├── outbox_dispatcher.dart      # picks pending rows, calls OutboxApi (invoked only by coordinator)
│   └── outbox_table.dart           # Drift table definition
├── cursor/
│   ├── sync_cursor_dao.dart
│   └── sync_cursor_table.dart
├── bootstrap/
│   └── bootstrap_service.dart      # snapshot fetch + apply + cursor init (invoked only by coordinator)
└── (existing dormant: hub_elector.dart, merge_strategy.dart, ...)
```

`pubspec.yaml` adds: `synchronized: ^3.x` (pub.dev, tekartik) — see §6.6.

### 6.2 `EventConsumer` lifecycle

`EventConsumer.tick()` is **never called directly** — only `SyncCoordinator` invokes it. External triggers (timer, foreground, manual pull-to-refresh, app boot) call `SyncCoordinator.requestSync(...)`, which serializes and coalesces them (see §6.6).

```dart
class EventConsumer {
  EventConsumer(this._db, this._eventStreamApi, this._dispatcher, this._cursorDao);
  final AppDatabase _db;
  final EventStreamApi _eventStreamApi;
  final EventDispatcher _dispatcher;
  final SyncCursorDao _cursorDao;

  /// Invoked exclusively by [SyncCoordinator] while holding the sync lock.
  Future<void> tick() async {
    final cursor = await _cursorDao.current();
    final result = await _eventStreamApi.fetchSince(cursor);
    return result.fold(
      (failure) => _handleFailure(failure),
      (page) => _applyPage(page),
    );
  }

  Future<void> _applyPage(EventStreamPage page) async {
    for (final event in page.events) {
      // Drift's `transaction` binds the active transaction to the current Dart
      // Zone. DAO calls made inside the closure (whether directly here or
      // nested via `_dispatcher.dispatch` → `EventHandler.apply` → DAO methods)
      // automatically join this transaction. No transaction handle is passed
      // around. This matches the project's existing pattern (see
      // `invoice_dao.dart:62`).
      await _db.transaction(() async {
        await _dispatcher.dispatch(event); // handler DAO calls inherit this tx
        await _cursorDao.advanceTo(event.cursor); // monotonic
      });
    }
  }
}
```

**Key invariants:**

1. **Atomic per-event:** every `(handler.apply + cursor.advance)` pair runs in a single Drift transaction. A crash mid-way leaves the cursor unchanged → event is reapplied on next tick. Idempotent handlers (§6.3) make replay safe.
2. **Transaction propagation is Zone-based, not parameter-based.** No `DriftTransaction` object is passed to handlers. Calling code MUST be inside `_db.transaction(() async {...})` when invoking `_dispatcher.dispatch(...)`. The dispatcher asserts this precondition at its boundary (§6.3).
3. **Strict ordering:** events are applied in stream order. If event N's handler throws, the cursor halts at N-1 and a `ConsumerHalted` state is emitted to the UI. No skipping (unknown event types are a separate case — see F-002 future revision).
4. **Single writer:** because the coordinator (§6.6) serializes `tick`/`drain`/`bootstrap`, no other code path can advance the cursor or mutate projection tables concurrently. Two overlapping timer fires are coalesced into one rerun by the coordinator, not into two parallel `tick()` calls.
5. **Backoff** on network failures: exponential, capped at 5 minutes between attempts. The coordinator stays in `backoff` state (visible to UI).

### 6.3 `EventDispatcher` and handlers

Handlers do NOT receive a transaction object. Drift propagates the active transaction through the Dart Zone — any DAO call made inside the enclosing `_db.transaction(() async {...})` block automatically joins it. The dispatcher's only job is event-type → handler lookup.

```dart
abstract class EventHandler<E extends DomainEvent> {
  Type get eventType;

  /// Called inside an open Drift transaction (Zone-propagated).
  /// Implementations call DAO methods directly; they MUST NOT call
  /// `_db.transaction(...)` (would create a nested transaction).
  /// Implementations MUST be idempotent: applying the same event twice
  /// produces the same DB state.
  Future<void> apply(E event);
}

class EventDispatcher {
  EventDispatcher(this._handlers, this._logger);
  final Map<Type, EventHandler> _handlers;
  final AppLogger _logger;

  /// Dispatches an event to its handler. Caller MUST be inside an open
  /// Drift transaction (`_db.transaction(() async {...})`); this is enforced
  /// by convention — only [EventConsumer], [OutboxDispatcher], and
  /// [BootstrapService] call `dispatch`, and each does so from inside a
  /// transaction owned by the [SyncCoordinator]'s lock.
  Future<void> dispatch(DomainEvent event) async {
    final handler = _handlers[event.runtimeType];
    if (handler == null) {
      // Forward-compatibility for unknown event types.
      // NOTE: F-002 (the policy contradiction with §6.2's "no skipping")
      // is tracked as a future revision. The chosen resolution will likely
      // persist unknown events to a `DeferredEvents` table rather than
      // simply skipping; this stub matches the original draft for now.
      _logger.warn('No handler for ${event.runtimeType} — skipping');
      return;
    }
    await handler.apply(event);
  }
}
```

**Why no `tx` parameter?** Drift's `_db.transaction(() async {...})` does not expose a `DriftTransaction` handle. The transaction is bound to `Zone.current` for the duration of the closure; all DAO method calls inside automatically participate. Passing a fake `tx` around would (a) not compile against Drift's actual API, and (b) create a shared-state bug if stored on the dispatcher instance — two concurrent ticks would mutate the same field. The single-writer invariant from §6.6 plus Zone propagation eliminates both problems.

**Handlers live alongside the feature whose tables they mutate.** For example:

- `feature_catalog/lib/src/data/sync/product_event_handlers.dart` — handles `ProductCreated`, `ProductUpdated`, `ProductDeleted`, `ProductPriceChanged`, …
- `feature_client/lib/src/data/sync/client_event_handlers.dart` — handles `ClientCreated` etc.
- `feature_invoice/lib/src/data/sync/invoice_event_handlers.dart` — handles `InvoiceIssued`, `InvoiceVoided`, `RectificativaIssued` (writing hash + QR into existing tables)

Each handler implementation imports its feature's existing DAOs and calls them as normal — the active transaction is invisible-but-bound by Drift's Zone machinery.

DI registers all handlers into the `EventDispatcher` map at app boot. The map key is the concrete `DomainEvent` subclass `Type` from the relevant `mollar_*_domain` package. `mollar_sync` itself does not import domain packages — it only knows the abstract `DomainEvent` base type. (Wire-DTO-to-`DomainEvent` decoding happens inside `mollar_pos_api`, which does import the domain packages — see §5.3.)

**Idempotency requirement:** every handler must be idempotent. If `ProductPriceChanged{productId: P, newPrice: 10.00}` is applied twice, the price stays 10.00. This is naturally true for upsert-by-id mutations; handlers writing logs or counters need explicit guards (e.g., `WHERE NOT EXISTS source_event_id`).

### 6.4 `OutboxDispatcher`

`OutboxDispatcher.drain()` is invoked exclusively by `SyncCoordinator` (see §6.6). External triggers (outbox row inserted, connectivity restored, periodic) call `SyncCoordinator.requestSync(...)`, which decides when to invoke `drain()` relative to `tick()`. This guarantees that no two dispatchers — outbox or consumer — mutate the cursor concurrently.

```dart
class OutboxDispatcher {
  OutboxDispatcher(
    this._db,
    this._outboxDao,
    this._outboxApi,
    this._dispatcher,
    this._cursorDao,
  );
  final AppDatabase _db;
  final OutboxDao _outboxDao;
  final OutboxApi _outboxApi;
  final EventDispatcher _dispatcher;
  final SyncCursorDao _cursorDao;

  /// Invoked exclusively by [SyncCoordinator] while holding the sync lock.
  Future<void> drain() async {
    while (true) {
      final pending = await _outboxDao.nextBatch(size: 10);
      if (pending.isEmpty) return;

      final result = await _outboxApi.publish(
        pending.map((row) => row.toEnvelope()).toList(),
      );

      await result.fold(
        (failure) async => _markRetry(pending, failure),
        (resultEvents) async {
          // Apply each returned event in its own per-event transaction.
          // The dispatcher's handler DAO calls inherit this transaction
          // via Drift's Zone-propagation (same pattern as §6.2).
          for (final event in resultEvents) {
            await _db.transaction(() async {
              await _dispatcher.dispatch(event); // e.g. InvoiceIssued
              await _cursorDao.advanceTo(event.cursor);
            });
          }
          // NOTE: F-006 (markAcked outside the dispatch transaction creates a
          // crash window) is a separate MAJOR finding tracked for a future
          // revision; the resolution is to move markAcked INTO the same
          // per-event transaction along with dispatch + cursor advance.
          await _outboxDao.markAcked(pending.map((r) => r.id).toList());
        },
      );
    }
  }
}
```

### 6.5 `BootstrapService`

```dart
class BootstrapService {
  Future<Either<Failure, Unit>> bootstrap() async {
    final snapshotResult = await _snapshotApi.fetch();
    return snapshotResult.flatMap((snapshot) async {
      await _db.transaction(() async {
        await _populateTables(snapshot);
        await _cursorDao.initializeAt(snapshot.lastEventId);
      });
      return Right(unit);
    });
  }

  Future<void> _populateTables(BootstrapSnapshot snapshot) async {
    // For each domain entity table (Products, Categories, Complements,
    // Clients, BusinessConfigs, Invoices, InvoiceHashes, …):
    // - clear local rows
    // - upsert all snapshot rows
    //
    // The OutboxEvents and AppliedEvents tables are NOT touched by bootstrap.
    // Locally-queued sales survive a re-bootstrap; they remain pending until
    // the OutboxDispatcher delivers them. Only entity-projection tables are
    // rebuilt from snapshot.
  }
}
```

Triggered when:

- User logs in and no `SyncCursor` exists yet (first-time setup), OR
- User triggers "factory reset and re-sync" from settings (P2)

In either case, the call MUST go through `SyncCoordinator.bootstrap()` (§6.6), never directly to `BootstrapService.bootstrap()`. The coordinator's lock guarantees no `tick` or `drain` can interleave with the snapshot apply.

UX: a full-screen progress page (replaces the current `InitialSyncPage`).

### 6.6 `SyncCoordinator` — the single-writer mutex

All sync writes funnel through `SyncCoordinator`. It is the only object that may invoke `EventConsumer.tick`, `OutboxDispatcher.drain`, or `BootstrapService.bootstrap`. It holds a `Lock` (from `package:synchronized`) that serializes those three operations. The single-writer invariant from §2 goal #7 is enforced here.

**Trigger sources** (all call into the coordinator, never into the underlying services):

| Source | Method | Behavior on contention |
| --- | --- | --- |
| App boot (after auth restored) | `requestSync(SyncTrigger.boot)` | Awaited |
| App foreground (resumed from background) | `requestSync(SyncTrigger.foreground)` | Coalesced |
| `Timer.periodic` (configurable, default 30 s) | `requestSync(SyncTrigger.periodic)` | Coalesced |
| Manual pull-to-refresh | `requestSync(SyncTrigger.manual)` | Coalesced (returns same Future) |
| Outbox row inserted | `requestSync(SyncTrigger.outboxNudge)` | Coalesced |
| Connectivity restored | `requestSync(SyncTrigger.outboxNudge)` | Coalesced |
| First-time login, factory reset | `bootstrap()` | Awaited; takes lock exclusively |

```dart
class SyncCoordinator {
  SyncCoordinator(this._consumer, this._outbox, this._bootstrap, this._state);
  final EventConsumer _consumer;
  final OutboxDispatcher _outbox;
  final BootstrapService _bootstrap;
  final SyncStateController _state; // exposes Stream<SyncState> to UI

  final Lock _lock = Lock(); // package:synchronized
  bool _rerunRequested = false;
  Completer<void>? _inFlight;

  /// Run a sync cycle: fetch & apply new events, then drain the outbox.
  /// Concurrent requests during an in-flight cycle are coalesced:
  /// at most one extra rerun is scheduled (any number of triggers fold
  /// into the same single rerun). All callers get the same Future.
  Future<void> requestSync(SyncTrigger trigger) {
    final existing = _inFlight;
    if (existing != null) {
      _rerunRequested = true;
      return existing.future;
    }
    final completer = Completer<void>();
    _inFlight = completer;

    // Schedule the locked section but return the completer immediately,
    // so concurrent callers can latch onto the same Future.
    unawaited(_runLocked(trigger).whenComplete(() {
      _inFlight = null;
      completer.complete();
    }));
    return completer.future;
  }

  Future<void> _runLocked(SyncTrigger trigger) async {
    await _lock.synchronized(() async {
      do {
        _rerunRequested = false;
        _state.emit(SyncState.running(trigger));
        try {
          await _consumer.tick();
          await _outbox.drain();
          _state.emit(SyncState.idle(lastSyncedAt: DateTime.now()));
        } on Object catch (e, st) {
          _state.emit(SyncState.error(e, st));
          break; // do not loop on error; backoff handled by scheduler
        }
      } while (_rerunRequested);
    });
  }

  /// Exclusive bootstrap. Blocks all sync activity until snapshot apply
  /// completes. Throws StateError if a SyncCursor already exists (caller
  /// should clear state first for factory-reset semantics).
  Future<Either<Failure, Unit>> bootstrap() {
    return _lock.synchronized(() => _bootstrap.bootstrap());
  }
}
```

**Invariants enforced by `SyncCoordinator`:**

1. **Single writer.** Any two of `tick`, `drain`, `bootstrap` are mutually exclusive over their full execution. Drift's internal write serialization is a lower-level safety net, but the coordinator's lock is the layer that lets the application reason about "exactly one sync cycle in flight."
2. **Coalescing, not queuing.** N concurrent trigger calls (e.g., 5 timer fires during a long network round-trip) produce at most one rerun after the current cycle, not 5 enqueued cycles. This prevents unbounded backlog when a slow tick competes with a fast timer.
3. **Shared Future for concurrent callers.** Manual pull-to-refresh and a coincident periodic tick get the same `Future`. The UI's pull-to-refresh spinner stops when the in-flight (possibly already-running) cycle completes.
4. **Bootstrap is exclusive.** While bootstrap holds the lock, no `requestSync` calls progress (they queue behind the lock). The UI displays the bootstrap progress page; once released, normal sync resumes.
5. **Error fail-fast.** If `tick` or `drain` throws, the cycle ends; the coordinator does NOT loop on `_rerunRequested`. The scheduler's exponential backoff (§6.2 invariant 5) is responsible for retry timing.

**Why a coordinator instead of just locking each method?**

- A per-method `Lock` would prevent overlapping `tick`s, but `tick` + `drain` could still interleave with each other — exactly the F-003 failure mode.
- A coordinator centralizes the *policy* (tick then drain, coalesce concurrent calls, expose unified state) in one place. Underlying services stay focused on their single responsibility (consume / drain / bootstrap), satisfying SRP.
- The coordinator is the only object that knows the order tick → drain matters. Underlying services don't need to coordinate with each other.

**DI wiring** (in `app/lib/src/di/injection.dart`): register `SyncCoordinator` as a singleton. Features and the scheduler resolve `SyncCoordinator`, not the underlying `EventConsumer`/`OutboxDispatcher` directly. The underlying services are package-private inside `mollar_sync` if possible, or registered as internal singletons used only by the coordinator's constructor.

**Testing the coordinator** (adds to §11.2):

- **Concurrency test**: invoke `requestSync` 100× simultaneously from 100 timers; assert exactly one cycle runs to completion at a time, and at most one additional rerun happens after the first cycle (i.e., 100 calls produce 2 cycles maximum, not 100).
- **Bootstrap-during-sync test**: start `requestSync`, immediately call `bootstrap`; assert bootstrap waits for the in-flight sync to finish, then runs exclusively.
- **Manual + periodic shared Future**: start a slow `requestSync(periodic)`, then call `requestSync(manual)` while it's running; assert both Futures complete at the same time with the same result.

---

## 7. Drift Schema Additions

Three new tables in `AppDatabase`:

### 7.1 `OutboxEvents`

```dart
class OutboxEvents extends Table {
  TextColumn get id => text()();                       // UUID v4 (also idempotency key)
  TextColumn get eventType => text()();                // e.g. 'SaleCreated'
  TextColumn get payloadJson => text()();              // serialized event payload
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get status => textEnum<OutboxStatus>()(); // pending | inFlight | acked | failed
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastErrorCode => text().nullable()();

  @override Set<Column> get primaryKey => {id};
}

enum OutboxStatus { pending, inFlight, acked, failed }
```

### 7.2 `SyncCursor` (singleton row)

```dart
class SyncCursors extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))(); // always 1
  TextColumn get lastEventId => text().nullable()();   // null = pre-bootstrap
  IntColumn get lastSequence => integer().nullable()();
  DateTimeColumn get lastSyncedAt => dateTime().nullable()();

  @override Set<Column> get primaryKey => {id};
}
```

### 7.3 `AppliedEvents` (audit ledger — uses `mollar_event_store`)

The existing `mollar_event_store.DriftEventStore` table is reused with a small schema extension if needed (`appliedAt` column). One row per applied event for debugging and replay support.

**All three tables must be wired in `app/lib/src/database/app_database.dart` per the project's "manually register all tables" rule** (see CLAUDE.md feedback on AppDatabase tables).

---

## 8. Auth Flow

A `feature_auth` (or extension to `feature_settings`) provides:

- A login screen (username/password — exact mechanism TBD pending backend contract)
- `flutter_secure_storage` for token persistence
- `AuthBloc` exposing `unauthenticated | authenticating | authenticated | refreshing` states
- `AuthInterceptor` (Dio) that:
  1. Attaches `Authorization: Bearer <accessToken>` to every request
  2. On 401, attempts refresh using the refresh token; on success, retries the original request once
  3. On refresh failure, emits `AuthFailure`, kicks user back to login, halts the consumer

**Device identity:** the existing `DeviceId` value object is sent as a header `X-Device-Id: <value>` on every request, supporting backend audit ("which tablet posted this sale"). The hub/terminal role distinction from `mollar_device_domain` becomes meaningless under this model — left dormant, not deleted.

**Open question** (see §13): is auth per-user, per-device, or per-tablet+business pairing? Pending backend contract.

---

## 9. UX Surfaces

### 9.1 Sync status indicator

A compact widget in the app bar (right side), driven by a `SyncStatusBloc` listening to `EventConsumer` state and `OutboxDao` row counts:

| State | Indicator |
| --- | --- |
| Idle, recently synced | Subtle check mark, "Sincronizado · hace 2 min" |
| Running | Animated spinner, "Sincronizando…" |
| Backoff (network) | Yellow dot, "Reintentando…" |
| Halted (handler failure) | Red dot, "Error de sincronización", tap → diagnostic page |
| Outbox pending > 0 | Badge with pending count, "3 ventas pendientes" |

### 9.2 Diagnostic page (P1)

Tap on the sync indicator → page showing:
- Last successful sync timestamp
- Current cursor position
- Outbox queue with row-level statuses + last error per row
- "Force re-sync now" button
- "Re-bootstrap from snapshot" button (with confirmation — destructive)

### 9.3 Receipt-print UX

When the cashier confirms a sale:
1. Outbox row inserted, optimistic receipt rendered on screen with status "Procesando…"
2. `OutboxDispatcher` POSTs synchronously; on success (typically <1 s online), the response carries the `InvoiceIssued` event with the legal hash + QR
3. Receipt UI swaps in the QR code and finalizes
4. If the tablet is offline: receipt shows "Pendiente de envío — el ticket legal se generará al reconectar"; the cashier can still print a paper receipt with that wording

This UX behavior is contingent on backend confirmation that `POST /events` returns the resulting `InvoiceIssued` event synchronously (open question §13).

---

## 10. Existing Code — Repurposing Map

Per user direction, **nothing is deleted**. This table records what each existing piece becomes under the new model.

| Existing component | Status under new model |
| --- | --- |
| `mollar_invoice_domain.InvoiceHashService` | Repurposed as **verifier**: when an `InvoiceIssued` event arrives, recompute the hash from the event payload and warn (telemetry-only) if it diverges from the backend's hash. Defense-in-depth. |
| `mollar_invoice_domain.VerifyHashChainUseCase` | Dormant. Backend owns chain integrity. |
| `mollar_invoice_domain` AEAT submission queue + retry use cases | Dormant. Backend handles AEAT. |
| `mollar_invoice_domain` issue / void / rectificativa use cases | Replaced by emitting outbox events; the use cases themselves can be thin shells that produce the event and insert it into the outbox. Their hash-computing internals stop being called. |
| `mollar_event_store` | **Promoted to first-class.** Becomes the applied-events ledger and the outbox event source. |
| `mollar_sync.DeltaBuilder` | Conceptually repurposed inside `EventConsumer` (fetch-since-cursor logic). The class itself may stay or be replaced; behavior preserved. |
| `mollar_sync.MergeStrategy` | Dormant. Backend is sole source of truth; no merge. |
| `mollar_sync.HubElector` + `SyncServer` + `SyncClient` | Dormant. No LAN peer-to-peer. |
| `mollar_sync.SyncEngineInitializer` | Replaced by a new `EventConsumer` initializer in `bootstrap.dart`. |
| Device enrollment hub/terminal pages | Replaced by the new login flow. The two existing pages (`DeviceEnrollmentPage`, `InitialSyncPage`) can be repurposed: one for login, one for snapshot-bootstrap progress. |
| `DeviceId` value object | Reused as `X-Device-Id` header. |
| Catalog / client / business CRUD use cases (write paths) | Dormant in the UI layer (no buttons that invoke them). The repository write methods themselves stop being called. |
| Drift tables `Hashes`, `Submissions`, `Counters` | Kept; populated by `InvoiceIssued` event handler with backend's data. |
| `feature_invoice` issue / submit / verify pages | Dormant or hidden. Receipt-display page is reused. |
| `mollar_design_system`, `mollar_l10n`, `mollar_core` | Unchanged. |

---

## 11. Testing Strategy

### 11.1 Unit tests

- **EventDispatcher**: handler lookup, unknown-event log-and-skip behavior
- **Each EventHandler**: given event + DB state, asserts resulting DB state. Use `NativeDatabase.memory()`. Idempotency test: apply event twice, assert state matches single-apply.
- **OutboxDispatcher**: success path, retry path, idempotency-key dedupe, batch ordering
- **BootstrapService**: snapshot application, cursor initialization, partial-failure rollback
- **`mollar_pos_api` mappers**: DTO ↔ domain round-trips
- **Failure mapping**: each HTTP scenario → expected `Failure` subtype

### 11.2 Integration tests

- **End-to-end consumer cycle** (in-memory DB + fake `EventStreamApi`): seed cursor, deliver a page of events, assert all tables updated correctly and cursor advanced
- **Crash recovery**: simulate crash mid-transaction, assert cursor rollback and replay produces same state
- **Outbox round-trip** with fake API returning `InvoiceIssued` synchronously, assert local invoice hash/QR populated
- **Bootstrap then incremental**: snapshot apply → first poll returns events newer than snapshot's cursor → state matches a fresh snapshot taken after those events

### 11.3 Out of scope for this spec

- Contract tests against the real backend (will be added once the API contract stabilizes — see open questions §13)
- Performance / load tests on the consumer (TBD when event volume estimates are known)

---

## 12. Migration / Rollout

This is a phased introduction. The plan is built across multiple specs/branches per the project's branch strategy (one branch per bounded context per DDD pattern — see DDD_RULES.md).

**Phase 0 — Foundation (this spec):** create `libraries/mollar_pos_api`, add Drift tables (`OutboxEvents`, `SyncCursors`), implement `EventConsumer`/`EventDispatcher`/`OutboxDispatcher`/`BootstrapService` against a fake API. No real backend required to merge.

**Phase 1 — Auth:** login screen, token storage, interceptor. Mockable until backend is reachable.

**Phase 2 — First domain integration:** wire one domain (e.g., catalog) end-to-end against the real backend. Validates the contract before fanning out.

**Phase 3 — Remaining domains:** clients, business config, invoices.

**Phase 4 — Sale outbox + receipt UX:** integrate outbox path with real `POST /events`.

**Phase 5 — Sync UX surfaces:** status indicator, diagnostic page.

**Phase 6 — Cleanup of dormant code:** *deferred to a future spec.* Not in scope here.

Each phase produces its own implementation plan. Phase 0 is the next step after this spec is approved.

---

## 13. Open Questions / Risks

These items are unknown and are flagged for resolution before or during Phase 2 (first real-backend integration). The design above is robust to any reasonable resolution of each, but specific implementation choices may need adjustment.

| # | Question | Affects | Resolution path |
| --- | --- | --- | --- |
| Q1 | What is the cursor format? Sequence number, monotonic timestamp, or opaque event UUID? | `SyncCursor` table schema, `EventStreamApi.fetchSince` parameter type | Backend API docs / direct discussion with backend owner |
| Q2 | Are events scoped per-business at the API level, or is there a global stream that the tablet filters client-side? | Auth scope, request shape, security | Backend API docs |
| Q3 | Is `POST /events` synchronous (returns the resulting `InvoiceIssued` event) or async (202 Accepted; the event arrives later via the next poll)? | Receipt-print UX (§9.3), `OutboxApi.publish` return type | Backend API docs |
| Q4 | Are the project's existing domain events (declared in `mollar_*_domain`) wire-compatible with the backend's event payloads? | DTO mapping volume in `mollar_pos_api` | Compare schemas; if compatible, mappers are near-trivial |
| Q5 | Polling interval, or is push (WebSocket / SSE) available? | Default consumer scheduler, P2 roadmap | Backend capability discussion |
| Q6 | Auth model: per-user login, per-device API key, per-tablet+business pairing? | Login screen UX, token storage, refresh logic | Backend API docs |
| Q7 | Does the backend deliver "tombstone" events for deletions, or are deletions implied (e.g., absence in next snapshot)? | Handler completeness for catalog/client deletions | Backend API docs |
| Q8 | Snapshot size — is it small enough to fetch in one request, or does it need pagination? | `BootstrapService` complexity | Empirical / backend API docs |

### Risks

1. **Backend contract drift** — the API is internal but may evolve faster than the tablet. *Mitigation:* anti-corruption layer (`mollar_pos_api`) absorbs DTO changes without leaking into features.
2. **Handler ordering bugs** — if an event references an entity that hasn't arrived yet (e.g., `SaleCreated` referencing a `Client` not yet seen), handler crashes. *Mitigation:* handlers must tolerate missing references gracefully (insert minimal placeholder rows + reconcile on later events). Specific behavior to be designed per-event in handler implementation plans.
3. **Verifactu hash divergence** — if the backend's hash for an `InvoiceIssued` event differs from the tablet's recomputation, this is either a backend bug or a wire-format mismatch. *Mitigation:* ship the recomputation as a passive verifier with telemetry; never block on it.
4. **Outbox unbounded growth** under prolonged outage — if the tablet is offline for days, the outbox grows. *Mitigation:* outbox is just rows; size is bounded by sale volume × outage duration. Monitoring (P2) surfaces this. No automatic eviction.
5. **Polling waste** — if the event stream is empty for hours, the tablet still polls every 30s. *Mitigation:* increase interval if backend has no push capability; revisit when push is offered.

---

## 14. Out of Scope (deferred)

Per explicit user direction: **no existing code is deleted** as part of this spec. The following cleanups are deferred to a future spec, expected after the new sync layer is proven in production:

- Pruning dormant `mollar_sync` hub-and-spoke code
- Removing dead invoice issuance/AEAT submission paths in `mollar_invoice_domain`
- Removing device hub/terminal enrollment pages and `DeviceRole` distinction
- Removing catalog/client/business CRUD write paths in features
- Removing legacy Drift tables (`Counters`, etc.) that become unused

These cleanups are bookkeeping, not functional changes. They can be done lazily.
