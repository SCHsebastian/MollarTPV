# DDD_RULES.md

This file enforces Domain-Driven Design patterns for the Mollar TPV monorepo.
**Any AI assistant or developer refactoring this codebase MUST follow these rules.**

---

## Table of Contents
1. [Ubiquitous Language](#1-ubiquitous-language)
2. [Bounded Contexts & Context Map](#2-bounded-contexts--context-map)
3. [Value Objects](#3-value-objects)
4. [Entities](#4-entities)
5. [Aggregates & Aggregate Roots](#5-aggregates--aggregate-roots)
6. [Domain Events (3-Layer Architecture)](#6-domain-events-3-layer-architecture)
7. [Domain Services](#7-domain-services)
8. [Refactor Branch Strategy](#8-refactor-branch-strategy)
9. [Compliance Checklist](#9-compliance-checklist)
10. [Presentation Layer Rules](#10-presentation-layer-rules)

---

## 1. Ubiquitous Language

Every bounded context maintains a glossary of terms. Code names MUST match domain language — no abbreviations, no developer jargon in domain layer.

### Global Terms (mollar_core)
| Domain Term | Code Name | Definition |
|---|---|---|
| NIF / CIF / NIE | `SpanishTaxId` | Spanish fiscal identity number (sealed: `Nif`, `Nie`, `Cif`) |
| Provincia | `Province` | Spanish province (INE 2-digit code) |
| IVA | `IvaType` | Spanish VAT rate (21%, 10%, 4%, 0%) |
| Fallo | `Failure` | Domain error (sealed: `ServerFailure`, `CacheFailure`, `ValidationFailure`) |
| Dinero | `Money` | Monetary amount with currency (EUR default) — ✅ DONE |

### Client Context (mollar_client_domain)
| Domain Term | Code Name | Definition |
|---|---|---|
| Cliente | `Client` | A person or business that receives invoices |
| Correo electrónico | `Email` | Validated email address — ✅ DONE |
| Teléfono | `PhoneNumber` | Validated phone number — ✅ DONE |
| Nombre del cliente | `ClientName` | Non-empty trimmed client name — ✅ DONE |

### Catalog Context (mollar_catalog_domain)
| Domain Term | Code Name | Definition |
|---|---|---|
| Producto | `Product` | A sellable item with price and tax rate |
| Categoría | `Category` | A grouping of products |
| Precio | `Price` | Tax-inclusive price (PVP) — use `Money` value object |
| Nombre del producto | `ProductName` | Non-empty product name — ✅ DONE |

### Invoice Context (mollar_invoice_domain)
| Domain Term | Code Name | Definition |
|---|---|---|
| Factura | `Invoice` | Aggregate root: a tax-compliant sale record |
| Línea de factura | `InvoiceLineItem` | A product entry within an invoice |
| Desglose fiscal | `TaxBreakdown` | Tax computation grouped by IVA rate |
| Pago | `PaymentEntry` | A payment applied to an invoice |
| Huella | `InvoiceHash` | SHA-256 hash in the Verifactu chain |
| Factura rectificativa | `Rectificativa` | A corrective invoice referencing an original |
| Anulación | `VoidedInvoice` | A voided/cancelled invoice |
| Serie | `InvoiceSeries` | Series prefix for invoice numbering (e.g., "AF2") — ✅ DONE |

### Settings Context (mollar_business_domain)
| Domain Term | Code Name | Definition |
|---|---|---|
| Configuración del negocio | `BusinessConfig` | Singleton: business identity, address, tax setup — ✅ DONE |
| Negocio configurado | `BusinessConfigured` | Domain event: first-time business setup — ✅ DONE |
| Configuración actualizada | `BusinessConfigUpdated` | Domain event: subsequent config updates — ✅ DONE |

### Device Context (mollar_device_domain)
| Domain Term | Code Name | Definition |
|---|---|---|
| Dispositivo | `Device` | Physical device registered in the TPV network |
| Identificador de dispositivo | `DeviceId` | Non-empty device identifier (D01, D02…) — ✅ exists |
| Nombre del dispositivo | `DeviceName` | Human-readable display name — ✅ exists |
| Rol del dispositivo | `DeviceRole` | Permissions tier: `owner`, `manager`, `terminal` — ✅ exists |
| Código de emparejamiento | `PairingCode` | 6-digit numeric one-time code for terminal registration — ✅ added |
| TPV Principal | `DeviceRole.owner` | The device running the sync server and acting as hub |
| Terminal | `DeviceRole.terminal` | A checkout-only device syncing from the hub |
| Enrolamiento | enrollment | The first-launch process of giving a device its identity in the network |

### Rules
- When adding a new concept, add it to the glossary FIRST, then write code.
- If a stakeholder uses a different word for an existing concept, update the glossary and rename in code.
- Spanish terms in comments are encouraged for tax/legal concepts (e.g., "desglose" for tax breakdown).

---

## 2. Bounded Contexts & Context Map

### Context Boundaries

Each bounded context owns its domain language, entities, and rules. Contexts communicate through **domain package interfaces only** — never feature-to-feature imports.

```
┌─────────────────────────────────────────────────────────────────┐
│                        Mollar TPV                               │
│                                                                 │
│  ┌───────────┐    ┌────────────┐    ┌───────────────────────┐   │
│  │  Client    │    │  Catalog   │    │      Invoice          │   │
│  │  Context   │    │  Context   │    │      Context          │   │
│  │           │    │           │    │                       │   │
│  │ Client    │◄───│ Product   │◄───│ Invoice (root)       │   │
│  │ Email     │ref │ Category  │ref │ ├─ LineItem           │   │
│  │ Phone     │    │ Price     │    │ ├─ TaxBreakdown       │   │
│  │ TaxId     │    │           │    │ ├─ PaymentEntry       │   │
│  └───────────┘    └────────────┘    │ └─ InvoiceHash       │   │
│        │                            └───────────────────────┘   │
│        │           ┌────────────┐             │                 │
│        └──────────►│  Settings  │◄────────────┘                 │
│         reads      │  Context   │         reads                 │
│                    │            │                                │
│                    │ Business   │                                │
│                    │ Config     │                                │
│                    └────────────┘                                │
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │              Cross-Cutting (mollar_core)                  │   │
│  │  SpanishTaxId · Province · IvaType · Money · Failure     │   │
│  │  UseCase · DomainEvent · EventBus · EventStore           │   │
│  └──────────────────────────────────────────────────────────┘   │
│                                                                 │
│  ┌──────────────────────────────────────────────────────────┐   │
│  │              Event Store (mollar_event_store)             │   │
│  │  Drift-backed persistent event storage                   │   │
│  └──────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

### Context Relationships
| Upstream | Downstream | Relationship | Mechanism |
|---|---|---|---|
| Client | Invoice | Customer reference | Invoice stores `clientId` + `clientNif` (copied at issuance, not a live reference) |
| Catalog | Invoice (via POS) | Product selection | POS reads products, creates line items — Invoice never imports Catalog directly |
| Settings | Invoice | Business identity for hashing | Invoice reads `BusinessConfig` for NIF, series prefix |
| Settings | Client | Province list | Shared via `mollar_core` `Province` value object |

### Rules
- A downstream context MUST NOT modify upstream data. Invoice cannot update a Client.
- When data crosses a context boundary, it is **copied as a value** (e.g., client NIF is copied into the invoice record at issuance time, not referenced).
- Shared kernel: `mollar_core` contains types used by multiple contexts. Changes here require review across all consumers.

---

## 3. Value Objects

### Definition
A **value object** is an immutable type with no identity, defined by its attributes. It is self-validating — invalid values cannot exist.

### Pattern (Dart/Flutter)

```dart
// Location: core/*_domain/lib/src/value_objects/
import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'email.freezed.dart';

@freezed
abstract class Email with _$Email {
  /// Private constructor — forces use of [create] factory.
  const factory Email._(String value) = _Email;

  /// Smart constructor: validates and normalizes.
  /// Returns Either so callers handle invalid input explicitly.
  static Either<ValidationFailure, Email> create(String raw) {
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return Left(ValidationFailure('Email cannot be empty'));
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return Left(ValidationFailure('Invalid email format'));
    }
    return Right(Email._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  /// Throws if invalid — use only when data is already validated.
  static Email fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));

  static final _emailRegex = RegExp(r'^[\w\.\-]+@[\w\.\-]+\.\w+$');
}
```

### Rules
1. **Self-validating**: The only way to create a value object is through its `create()` factory or `fromTrusted()`.
2. **Immutable**: Use `@freezed` or manual `==`/`hashCode`. No setters, no mutation.
3. **No identity**: Value objects do NOT have an `id` field. Two value objects with the same attributes are equal.
4. **Either for user input**: `create()` returns `Either<ValidationFailure, T>` — never throws for expected invalid input.
5. **fromTrusted for DB reads**: When reading from the database (data already validated at write time), use `fromTrusted()` which throws on corruption.
6. **Location**: Value objects shared across contexts go in `mollar_core`. Context-specific value objects go in their `*_domain` package under `lib/src/value_objects/`.
7. **Replace raw primitives**: Anywhere you see a `String` or `double` that has validation rules or formatting, it should be a value object.

### Existing Value Objects
- `SpanishTaxId` (mollar_core) — ✅ follows pattern
- `Province` (mollar_core) — ✅ follows pattern
- `IvaType` (mollar_core) — ✅ enum, acceptable

### Value Objects TO CREATE
| Value Object | Package | Replaces | Validation |
|---|---|---|---|
| `Money` | mollar_core | raw `double` amounts | Non-negative, 2 decimal precision, EUR default |
| `Email` | mollar_client_domain | `String?` in Client | Email regex, lowercase, trimmed |
| `PhoneNumber` | mollar_client_domain | `String?` in Client | Spanish phone format, trimmed |
| `ClientName` | mollar_client_domain | `String` in Client | Non-empty, trimmed |
| `ProductName` | mollar_catalog_domain | `String` in Product | Non-empty, trimmed |
| `InvoiceSeries` | mollar_core | `String` series prefix | Non-empty, uppercase, alphanumeric — ✅ DONE |

---

## 4. Entities

### Definition
An **entity** has a unique identity (`id`) that persists across state changes. Unlike value objects, two entities with the same attributes but different IDs are NOT equal.

### Pattern

```dart
// Location: core/*_domain/lib/src/entities/
@freezed
abstract class Client with _$Client {
  /// Private named constructor enables adding domain methods.
  const Client._();

  const factory Client({
    required String id,
    required ClientName name,
    required SpanishTaxId nif,
    Email? email,
    PhoneNumber? phone,
    String? street,
    String? postalCode,
    String? city,
    Province? province,
  }) = _Client;

  // ── Domain Behavior ──
  // Business rules live HERE, not in BLoCs or repositories.

  /// Whether this client has enough data to appear on a legal invoice.
  bool get canReceiveInvoice => true; // NIF is required, so always true

  /// Whether the client has a complete postal address.
  bool get hasCompleteAddress =>
      street != null &&
      postalCode != null &&
      city != null &&
      province != null;
}
```

### Rules
1. **Identity by ID**: Entities compare by `id`, not by attributes. Freezed handles this when `id` is in the constructor.
2. **Domain behavior on the entity**: If a business rule depends only on the entity's own state, it belongs as a method/getter on the entity — NOT in a BLoC, NOT in a use case, NOT in a repository.
3. **Use value objects for fields**: Replace raw `String`/`double` fields with value objects wherever validation exists.
4. **Private named constructor**: Always include `const EntityName._();` to enable adding methods to Freezed classes.
5. **No persistence logic**: Entities know nothing about databases, DAOs, or serialization. That's the data layer's job.

### Smell Test: "Where does this logic belong?"
| Question | Answer |
|---|---|
| Does it depend only on THIS entity's state? | → Entity method |
| Does it depend on multiple entities or external data? | → Domain Service |
| Does it orchestrate a workflow (validate → persist → publish event)? | → Use Case |
| Does it transform data for the UI? | → BLoC or presentation mapper |
| Does it read/write to the database? | → Repository / DAO |

---

## 5. Aggregates & Aggregate Roots

### Definition
An **aggregate** is a cluster of entities and value objects treated as a single unit for data changes. The **aggregate root** is the entry point — all modifications to children go through the root.

### Pattern

```dart
// The aggregate root controls its children.
// Children are NEVER persisted or modified independently.
@freezed
abstract class Invoice with _$Invoice {
  const Invoice._();

  const factory Invoice({
    required String id,
    required InvoiceSeries series,
    required int sequenceNumber,
    required DateTime issuedAt,
    required SpanishTaxId emitterNif,
    // Children — owned by this aggregate
    required List<InvoiceLineItem> lineItems,
    required List<TaxBreakdown> taxBreakdowns,
    required List<PaymentEntry> payments,
    // ...
  }) = _Invoice;

  // ── Aggregate Invariants ──
  // These rules MUST hold at all times.

  /// Total amount must equal sum of line items.
  Money get totalAmount => lineItems.fold(
    Money.zero,
    (sum, item) => sum + item.totalPrice,
  );

  /// An invoice is fully paid when payments cover the total.
  bool get isFullyPaid =>
      payments.fold(Money.zero, (sum, p) => sum + p.amount) >= totalAmount;
}
```

### Rules
1. **Repository per aggregate root**: One repository per aggregate root, NOT per entity. `InvoiceRepository` manages Invoice + LineItems + Payments atomically. There is NO `LineItemRepository`.
2. **Children have no independent repository**: `InvoiceLineItem`, `TaxBreakdown`, `PaymentEntry` are persisted/loaded through `InvoiceRepository` only.
3. **Invariants on the root**: Business rules that span the aggregate (e.g., "total must match line items") are methods on the root entity.
4. **Atomicity**: Creating/updating an aggregate is an all-or-nothing operation. Use database transactions in the repository implementation.
5. **Reference by ID across aggregates**: Aggregates reference each other by ID only. Invoice stores `clientId`, NOT a `Client` object.

### Aggregate Map
| Aggregate Root | Children | Context |
|---|---|---|
| `Client` | (none currently — may add `ContactMethod[]` later) | Client |
| `Category` | (none) | Catalog |
| `Product` | (none) | Catalog |
| `Invoice` | `InvoiceLineItem[]`, `TaxBreakdown[]`, `PaymentEntry[]`, `InvoiceHash` | Invoice |
| `BusinessConfig` | (singleton, no children) | Settings |

---

## 6. Domain Events (3-Layer Architecture)

### Overview
Domain events capture **something meaningful that happened** in the domain. This codebase uses a 3-layer persistent event architecture.

```
┌──────────────────────────────────────────────────────────┐
│ Layer 1: Domain Event Definitions (pure domain)          │
│ Location: mollar_core (base) + each *_domain package     │
│ No I/O, no infrastructure. Just the vocabulary.          │
├──────────────────────────────────────────────────────────┤
│ Layer 2: Event Store (persistent Drift table)            │
│ Location: core/mollar_event_store                        │
│ Persists events to SQLite. Crash-safe. Audit trail.      │
├──────────────────────────────────────────────────────────┤
│ Layer 3: Event Bus (in-memory reactive dispatch)         │
│ Location: mollar_core (interface) + app/ (impl)          │
│ Stream-based pub/sub. Dispatches AFTER persistence.      │
└──────────────────────────────────────────────────────────┘
```

### Layer 1: Domain Event Definitions

```dart
// In mollar_core/lib/src/events/domain_event.dart
abstract class DomainEvent {
  /// Unique event identifier.
  String get eventId;

  /// ID of the aggregate that produced this event.
  String get aggregateId;

  /// Type name of the aggregate (e.g., 'Client', 'Invoice').
  String get aggregateType;

  /// When this event occurred in the domain.
  DateTime get occurredAt;

  /// Serializable payload for persistence.
  Map<String, dynamic> toPayload();

  /// Human-readable event type (e.g., 'ClientCreated').
  String get eventType;
}
```

```dart
// In mollar_client_domain/lib/src/events/
class ClientCreated extends DomainEvent {
  final String clientId;
  final String clientName;
  final String clientNif;

  ClientCreated({
    required this.clientId,
    required this.clientName,
    required this.clientNif,
  });

  @override
  String get eventId => _id;
  final String _id = const Uuid().v4();

  @override
  String get aggregateId => clientId;

  @override
  String get aggregateType => 'Client';

  @override
  DateTime get occurredAt => DateTime.now();

  @override
  String get eventType => 'ClientCreated';

  @override
  Map<String, dynamic> toPayload() => {
    'clientId': clientId,
    'clientName': clientName,
    'clientNif': clientNif,
  };
}
```

### Layer 2: Event Store

```dart
// In core/mollar_event_store/lib/src/event_store.dart
abstract class EventStore {
  /// Persist an event. MUST be called before dispatch.
  Future<void> persist(DomainEvent event);

  /// Retrieve all events for an aggregate (audit trail).
  Future<List<StoredEvent>> getByAggregate(String aggregateId);

  /// Retrieve events not yet dispatched (crash recovery).
  Future<List<StoredEvent>> getUndispatched();

  /// Mark an event as dispatched after successful broadcast.
  Future<void> markDispatched(String eventId);

  /// Retrieve all events of a given type (analytics/reporting).
  Future<List<StoredEvent>> getByType(String eventType);
}
```

Drift table backing the store:
```dart
// In core/mollar_event_store/lib/src/tables/
class DomainEvents extends Table {
  TextColumn get eventId => text()();
  TextColumn get aggregateType => text()();
  TextColumn get aggregateId => text()();
  TextColumn get eventType => text()();
  TextColumn get payload => text()();        // JSON-encoded
  DateTimeColumn get occurredAt => dateTime()();
  BoolColumn get dispatched => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {eventId};
}
```

### Layer 3: Event Bus

```dart
// Interface in mollar_core
abstract class EventBus {
  /// Persist THEN broadcast. This is the only public publish method.
  Future<void> publish(DomainEvent event);

  /// Subscribe to a specific event type.
  Stream<T> on<T extends DomainEvent>();

  /// All events (for debugging/logging).
  Stream<DomainEvent> get allEvents;

  /// Replay undispatched events after app restart.
  Future<void> replayUndispatched();
}
```

### Rules
1. **Persist before dispatch**: `publish()` MUST write to EventStore BEFORE broadcasting to in-memory subscribers. If the app crashes after persistence but before dispatch, `replayUndispatched()` recovers on next launch.
2. **Use cases publish events**: Events are published from use cases, NOT from BLoCs, NOT from repositories.
3. **Events are past tense**: `ClientCreated`, `InvoiceIssued`, `PaymentApplied` — they describe something that already happened.
4. **Events are immutable**: Once created, an event is never modified.
5. **Events carry data, not references**: Include the relevant data (clientId, clientName) — NOT entity objects.
6. **One event per significant domain action**: Don't publish events for queries (getClients). Only for commands that change state.
7. **Naming convention**: `{AggregateRoot}{PastTenseVerb}` — `ClientCreated`, `ClientUpdated`, `ClientDeleted`, `InvoiceIssued`, `InvoiceVoided`.

### Events Per Bounded Context
| Context | Events |
|---|---|
| Client | `ClientCreated`, `ClientUpdated`, `ClientDeleted` |
| Catalog | `CategoryCreated`, `CategoryUpdated`, `CategoryDeleted`, `ProductCreated`, `ProductUpdated`, `ProductDeleted` |
| Invoice | `InvoiceIssued`, `InvoiceVoided`, `RectificativaIssued`, `PaymentApplied` |
| Settings | `BusinessConfigured`, `BusinessConfigUpdated` |
| Device | `HubRegistered`, `TerminalPaired` |

---

## 7. Domain Services

### Definition
A **domain service** encapsulates domain logic that doesn't belong to a single entity or value object. It is **stateless**, has **no side effects** (no I/O), and operates on domain types only.

### Pattern

```dart
// Location: core/*_domain/lib/src/services/
class TaxBreakdownCalculator {
  const TaxBreakdownCalculator();

  /// Pure computation: line items → tax breakdown.
  /// No database access, no event publishing.
  TaxBreakdownResult calculate(List<InvoiceLineItem> lineItems) {
    // ... grouping by IVA rate, banker's rounding
  }
}
```

### Rules
1. **Stateless**: `const` constructor, no mutable fields.
2. **Pure functions**: Given the same input, always returns the same output. No I/O.
3. **When to create one**: When logic requires multiple entities/value objects as input and doesn't belong to any single aggregate.
4. **When NOT to create one**: If the logic depends only on one entity's state → put it on the entity. If it involves persistence → it's a use case.
5. **Registered in DI**: Domain services are registered as lazy singletons (they're stateless, one instance is fine).

### Existing Domain Services
| Service | Context | Purpose |
|---|---|---|
| `InvoiceHashService` | Invoice | SHA-256 Verifactu hash computation |
| `TaxBreakdownCalculator` | Invoice | Tax desglose calculation |
| `InvoiceQrService` | Invoice | AEAT QR URL generation |

---

## 8. Refactor Branch Strategy

### Order of Bounded Contexts
1. **Client** — simplest, becomes the reference implementation
2. **Catalog** — slightly more complex (two aggregate roots)
3. **Invoice** — most complex, richest domain
4. **Settings** — singleton aggregate, unusual shape

### Order of DDD Patterns Per Context
For each bounded context, create one branch per pattern:

```
refactor/{context}-value-objects      # Step 1: Replace primitives with value objects
refactor/{context}-aggregates         # Step 2: Add domain behavior to entities, formalize aggregate boundaries
refactor/{context}-domain-events      # Step 3: Define events, wire into use cases
refactor/{context}-domain-services    # Step 4: Extract/formalize domain services (if needed)
refactor/{context}-ubiquitous-lang    # Step 5: Rename code to match glossary, add documentation
```

### Example: Client Context Full Branch Sequence
```
refactor/client-value-objects         → Email, PhoneNumber, ClientName
refactor/client-aggregates            → Enrich Client entity with domain methods
refactor/client-domain-events         → ClientCreated, ClientUpdated, ClientDeleted
refactor/client-domain-services       → (skip if none needed)
refactor/client-ubiquitous-lang       → Rename any mismatched terms, add glossary comments
```

### Branch Rules
- Each branch is **small and reviewable** (1-2 hours of work max).
- Each branch must pass `melos run analyze` and `melos run test` before merge.
- Each branch updates this file's glossary/checklist if new patterns are introduced.
- Branches merge to `main` sequentially — no parallel context refactors.

---

## 9. Compliance Checklist

Use this checklist when refactoring any bounded context. Every item must be verified before the context is considered "DDD-complete."

### Per-Context Checklist

- [ ] **Ubiquitous Language**: All entities, value objects, and events use names from the glossary (Section 1)
- [ ] **Value Objects**: All validated/formatted fields use value objects instead of raw primitives
- [ ] **Entity Behavior**: Business rules that depend on entity state are methods on the entity, NOT in BLoCs or use cases
- [ ] **Aggregate Boundaries**: Children are only accessed through the aggregate root's repository
- [ ] **Domain Events**: Every state-changing use case publishes an appropriate domain event
- [ ] **Events Persisted**: Events are written to EventStore before in-memory dispatch
- [ ] **Domain Services**: Pure computational logic spanning multiple entities is in domain services, not use cases
- [ ] **No Logic Leaks**: BLoCs do NOT contain business rules — they only dispatch use cases and map results to UI state
- [ ] **Repository Contracts**: Repository interfaces are in the domain package, typed with domain entities and value objects (not Drift records)
- [ ] **Tests Updated**: All existing tests pass + new tests cover value object validation, entity behavior, and event publishing

### Smell Tests (Red Flags)
If you see any of these, the DDD rules are being violated:

| Smell | Violation | Fix |
|---|---|---|
| BLoC validates business rules (e.g., checking NIF format) | Logic leak into presentation | Move to value object `create()` or entity method |
| Repository implementation contains business logic | Logic leak into data layer | Move to domain service or entity |
| Use case has complex `if/else` on entity fields | Missing entity behavior | Move to entity method |
| Raw `String` with regex validation in use case | Missing value object | Create a value object |
| `double` used for money anywhere | Missing `Money` value object | Replace with `Money` |
| Child entity has its own repository | Aggregate boundary violation | Access through root's repository |
| Feature imports another feature's entity | Bounded context violation | Use ID reference or shared core type |
| Event class in a BLoC file | Domain event confused with UI event | Move to `*_domain` package `/events/` |
| Sealed class used for screen or form UI state | Presentation rule violation | Replace with single `Equatable` data class + `Status` enum |
| Form `FormzInput` contains regex or business logic | Logic leak into UI | Delegate to domain VO `create()` — input only wraps it |
| Form Cubit dispatches to parent BLoC to submit | Tight coupling | Form Cubit injects use cases directly |

---

## 10. Presentation Layer Rules

These rules govern the `presentation/` layer of every feature. They are as strictly enforced as the domain rules above.

### Rule 1: Single `Equatable` data class for all UI state

**ALL** BLoC/Cubit states — screens AND forms — use one data class, never a sealed class.

```dart
// ✅ CORRECT
enum Status { initial, loading, success, failure }

class ClientListState extends Equatable {
  const ClientListState({
    this.status = Status.initial,
    this.clients = const [],
    this.error,
  });
  final Status status;
  final List<Client> clients;
  final Failure? error;

  bool get isLoading => status == Status.loading;
  bool get hasError => status == Status.failure && error != null;

  ClientListState copyWith({Status? status, List<Client>? clients, Failure? error}) =>
      ClientListState(
        status: status ?? this.status,
        clients: clients ?? this.clients,
        error: error ?? this.error,
      );

  @override
  List<Object?> get props => [status, clients, error];
}

// ❌ WRONG — sealed class for UI state
sealed class ClientState {}
class ClientLoading extends ClientState {}
class ClientLoaded extends ClientState { final List<Client> clients; ... }
```

**Why**: The single data class allows stale-data-while-reloading (show old list while new data loads), avoids rebuilding when unrelated fields change, and is far less boilerplate.

### Rule 2: `formz` for all form state

Every form uses `formz`. Each field is a `FormzInput` that delegates to its domain VO:

```dart
// Location: features/feature_xxx/lib/src/presentation/form/inputs/
class NameInput extends FormzInput<String, ClientNameValidationError> {
  const NameInput.pure() : super.pure('');
  const NameInput.dirty(super.value) : super.dirty();

  @override
  ClientNameValidationError? validator(String value) =>
      ClientName.create(value).fold(
        (f) => f.code as ClientNameValidationError,
        (_) => null,
      );
}
```

**Rules**:
- `FormzInput` contains **zero** validation logic — it only calls the VO `create()` and casts the error code.
- Optional fields (email, phone): return `null` when `value.trim().isEmpty` — the input is only `dirty`-validated when non-empty.
- Use `FormzSubmissionStatus` for the submission lifecycle (replaces manual `isLoading` booleans).
- Use `Formz.validate([...])` for the `isValid` getter.

### Rule 3: Form Cubits own their lifecycle

Forms use `Cubit` (not `Bloc`). Field changes don't need events — they are method calls:

```dart
class ClientFormCubit extends Cubit<ClientFormState> {
  ClientFormCubit(this._createUseCase, this._updateUseCase)
      : super(const ClientFormState());

  final CreateClientUseCase _createUseCase;
  final UpdateClientUseCase _updateUseCase;

  void onNameChanged(String value) =>
      emit(state.copyWith(name: NameInput.dirty(value)));

  Future<void> submit() async {
    if (!state.isValid) {
      emit(state.copyWith(/* mark all dirty */));
      return;
    }
    emit(state.copyWith(status: FormzSubmissionStatus.inProgress));
    final result = await _createUseCase(/* params from state */);
    result.fold(
      (f) => emit(state.copyWith(status: FormzSubmissionStatus.failure, submissionError: f)),
      (_) => emit(state.copyWith(status: FormzSubmissionStatus.success)),
    );
  }
}
```

**Rules**:
- Form Cubits inject use cases **directly** — never dispatch to a parent BLoC.
- On `FormzSubmissionStatus.success`: a `BlocListener` in the parent widget pops the dialog and triggers the parent BLoC to reload.
- Registered as **factories** in DI (new instance per dialog open).

### Rule 4: No logic in the UI layer

The BLoC/Cubit's only job is to call use cases and map results to state. The widget's only job is to render state and call Cubit methods.

```dart
// ✅ CORRECT — Cubit maps failure to state, widget reads it
onPressed: () => context.read<ClientFormCubit>().submit()

// ❌ WRONG — widget contains logic
onPressed: () {
  if (_nameCtrl.text.isEmpty) { /* ... */ }
}
```
