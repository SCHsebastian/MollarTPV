# Event-Replicated Backend Integration — Design Spec

**Date:** 2026-04-29
**Status:** Draft — pending review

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
│  │  EventConsumer · EventDispatcher · OutboxDispatcher│   │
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
| Manejador de evento | `EventHandler` | Pure function `(event, transaction) → unit` mutating local DB |
| Despachador | `EventDispatcher` | Registry routing events to their handlers |
| Consumidor | `EventConsumer` | Background worker polling the backend's event stream |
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
├── consumer/
│   ├── event_consumer.dart         # the polling worker
│   ├── consumer_scheduler.dart     # Timer.periodic + foreground triggers
│   └── consumer_state.dart         # idle | running | backoff | halted
├── dispatcher/
│   ├── event_dispatcher.dart       # Map<EventType, EventHandler>
│   └── event_handler.dart          # abstract EventHandler<E extends DomainEvent>
├── outbox/
│   ├── outbox_dispatcher.dart      # picks pending rows, calls OutboxApi
│   └── outbox_table.dart           # Drift table definition
├── cursor/
│   ├── sync_cursor_dao.dart
│   └── sync_cursor_table.dart
├── bootstrap/
│   └── bootstrap_service.dart      # snapshot fetch + apply + cursor init
└── (existing dormant: hub_elector.dart, merge_strategy.dart, ...)
```

### 6.2 `EventConsumer` lifecycle

```dart
class EventConsumer {
  // Triggered by:
  //  - app boot (after auth session restored)
  //  - app foreground (resumed from background)
  //  - Timer.periodic (default 30s; configurable in BusinessConfig)
  //  - manual user pull-to-refresh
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
      await _db.transaction(() async {
        await _dispatcher.dispatch(event); // mutates local tables
        await _cursorDao.advanceTo(event.sequence); // monotonic
      });
    }
  }
}
```

**Key invariants:**

1. Every `(handler.apply + cursor.advance)` runs in a single Drift transaction. Crash mid-way leaves cursor unchanged → event is reapplied on next tick.
2. The consumer applies events strictly in stream order. If event N fails to apply (e.g., handler throws), the cursor halts at N-1 and a `ConsumerHalted` state is emitted to the UI sync indicator. No skipping.
3. Backoff on network failures: exponential, capped at 5 minutes between attempts. Stays in `backoff` state.

### 6.3 `EventDispatcher` and handlers

```dart
abstract class EventHandler<E extends DomainEvent> {
  Type get eventType;
  Future<void> apply(E event, DriftTransaction tx);
}

class EventDispatcher {
  EventDispatcher(this._handlers);
  final Map<Type, EventHandler> _handlers;

  Future<void> dispatch(DomainEvent event) async {
    final handler = _handlers[event.runtimeType];
    if (handler == null) {
      // P1 forward-compatibility: log + skip (do NOT halt)
      _logger.warn('No handler for ${event.runtimeType} — skipping');
      return;
    }
    await handler.apply(event, _currentTx);
  }
}
```

**Handlers live alongside the feature whose tables they mutate.** For example:

- `feature_catalog/lib/src/data/sync/product_event_handlers.dart` — handles `ProductCreated`, `ProductUpdated`, `ProductDeleted`, `ProductPriceChanged`, …
- `feature_client/lib/src/data/sync/client_event_handlers.dart` — handles `ClientCreated` etc.
- `feature_invoice/lib/src/data/sync/invoice_event_handlers.dart` — handles `InvoiceIssued`, `InvoiceVoided`, `RectificativaIssued` (writing hash + QR into existing tables)

DI registers all handlers into the `EventDispatcher` map at app boot.

**Idempotency requirement:** every handler must be idempotent. If `ProductPriceChanged{productId: P, newPrice: 10.00}` is applied twice, the price stays 10.00. This is naturally true for upsert-by-id mutations; handlers writing logs or counters need explicit guards.

### 6.4 `OutboxDispatcher`

```dart
class OutboxDispatcher {
  // Triggered after every outbox insert + on connectivity-restored.
  Future<void> drain() async {
    while (true) {
      final pending = await _outboxDao.nextBatch(size: 10);
      if (pending.isEmpty) return;

      final result = await _outboxApi.publish(
        pending.map((row) => row.toEnvelope()).toList(),
      );

      await result.fold(
        (failure) => _markRetry(pending, failure),
        (resultEvents) async {
          for (final event in resultEvents) {
            await _db.transaction(() async {
              await _dispatcher.dispatch(event); // e.g. InvoiceIssued
              await _cursorDao.advanceTo(event.sequence);
            });
          }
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

UX: a full-screen progress page (replaces the current `InitialSyncPage`).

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
