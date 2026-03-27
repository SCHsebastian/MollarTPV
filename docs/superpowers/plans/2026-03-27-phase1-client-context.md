# Phase 1: Client Context (Reference Implementation) — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Refactor the Client bounded context to be the DDD reference implementation — value objects, enriched aggregate, domain events, and ubiquitous language. All subsequent contexts follow the patterns established here.

**Architecture:** Client is the simplest bounded context (flat aggregate, no children, simple CRUD). It gets three value objects (`ClientName`, `Email`, `PhoneNumber`), entity behavior methods, three domain events wired through the `EventBus`, and glossary-aligned documentation.

**Tech Stack:** Dart 3.11, fpdart 1.1, freezed, flutter_bloc, mocktail, bloc_test, drift

**Prerequisite:** Phase 0 must be merged (DomainEvent, EventBus, Money, EventStore exist in mollar_core/mollar_event_store).

**Reference:** `DDD_RULES.md` Sections 1 (Client glossary), 3 (Value Objects), 4 (Entities), 5 (Aggregates), 6 (Domain Events)

---

## Branches (4 total, execute in order)

### Branch 1: `refactor/client-value-objects`

**Scope:** Create `ClientName`, `Email`, `PhoneNumber` value objects. Update `Client` entity to use them. Update data layer mappers, use cases, BLoC, and tests.

**Key files to modify:**
- Create: `core/mollar_client_domain/lib/src/value_objects/client_name.dart`
- Create: `core/mollar_client_domain/lib/src/value_objects/email.dart`
- Create: `core/mollar_client_domain/lib/src/value_objects/phone_number.dart`
- Modify: `core/mollar_client_domain/lib/src/entities/client.dart` — fields become VOs
- Modify: `features/feature_client/lib/src/data/repositories/client_repository_impl.dart` — `fromTrusted()` mappers
- Modify: `features/feature_client/lib/src/domain/usecases/create_client_use_case.dart` — remove manual validation
- Modify: `features/feature_client/lib/src/domain/usecases/update_client_use_case.dart` — remove manual validation
- Modify: `features/feature_client/lib/src/presentation/bloc/client_bloc.dart` — construct VOs from raw strings
- Update all existing tests

**Tasks (follow DDD_RULES.md Section 3 pattern):**

- [ ] Create `ClientName` VO with `create(String)` → `Either<ValidationFailure, ClientName>`, `fromTrusted()`. Validation: non-empty after trim.
- [ ] Test `ClientName`: empty rejection, whitespace-only rejection, valid creation, trimming, equality.
- [ ] Create `Email` VO with `create(String)` → `Either<ValidationFailure, Email>`. Validation: email regex, lowercase, trim.
- [ ] Test `Email`: empty rejection, invalid format, normalization (lowercase, trim), valid creation.
- [ ] Create `PhoneNumber` VO with `create(String)` → `Either<ValidationFailure, PhoneNumber>`. Validation: Spanish phone format, trim.
- [ ] Test `PhoneNumber`: empty rejection, invalid format, trimming, valid Spanish numbers.
- [ ] Update `Client` entity: `name` → `ClientName`, add `Email? email`, add `PhoneNumber? phone`.
- [ ] Export VOs from `mollar_client_domain` barrel file.
- [ ] Run `melos run generate` for freezed.
- [ ] Add `email` and `phone` columns to `Clients` Drift table.
- [ ] Update `ClientRepositoryImpl._toDomain()` to use `ClientName.fromTrusted()`, `Email.fromTrusted()`, `PhoneNumber.fromTrusted()`.
- [ ] Update `ClientRepositoryImpl.createClient()`/`updateClient()` to extract `.value` from VOs.
- [ ] Run `melos run generate` for Drift.
- [ ] Refactor `CreateClientUseCase`: remove manual name validation and NIF parsing. Accept `ClientName`, `Email?`, `PhoneNumber?` in params.
- [ ] Refactor `UpdateClientUseCase`: same VO params changes.
- [ ] Update `ClientBloc`: construct VOs from raw strings in event handlers. Handle `Left` as error states.
- [ ] Keep `ClientEvent` with raw `String` fields (UI passes strings, BLoC constructs VOs).
- [ ] Update `ClientFormDialog` to include email and phone fields.
- [ ] Update ALL existing tests for new VO types.
- [ ] `melos run analyze` && `melos run test` — all green.

---

### Branch 2: `refactor/client-aggregates`

**Scope:** Enrich `Client` entity with domain behavior. Add private named constructor and business rule methods.

**Key files to modify:**
- Modify: `core/mollar_client_domain/lib/src/entities/client.dart`
- Create: `core/mollar_client_domain/test/entities/client_behavior_test.dart`

**Tasks (follow DDD_RULES.md Section 4 pattern):**

- [ ] Add private named constructor `const Client._();` to enable methods on Freezed class.
- [ ] Add `bool get canReceiveInvoice` — returns `true` (NIF is required field, always valid).
- [ ] Add `bool get hasCompleteAddress` — checks street, postalCode, city, province all non-null.
- [ ] Add `bool get hasContactInfo` — checks email or phone is non-null.
- [ ] Run `melos run generate`.
- [ ] Write tests for all three getters with true/false variants.
- [ ] `melos run analyze` && `melos run test`.

---

### Branch 3: `refactor/client-domain-events`

**Scope:** Define `ClientCreated`, `ClientUpdated`, `ClientDeleted` events. Wire into use cases via `EventBus`. Update DI and tests.

**Key files to create/modify:**
- Create: `core/mollar_client_domain/lib/src/events/client_created.dart`
- Create: `core/mollar_client_domain/lib/src/events/client_updated.dart`
- Create: `core/mollar_client_domain/lib/src/events/client_deleted.dart`
- Modify: `features/feature_client/lib/src/domain/usecases/create_client_use_case.dart` — inject EventBus, publish
- Modify: `features/feature_client/lib/src/domain/usecases/update_client_use_case.dart` — inject EventBus, publish
- Modify: `features/feature_client/lib/src/domain/usecases/delete_client_use_case.dart` — inject EventBus, publish
- Modify: `features/feature_client/lib/src/di/client_injection.dart` — inject EventBus into use cases
- Modify: `core/mollar_client_domain/pubspec.yaml` — add uuid dependency

**Tasks (follow DDD_RULES.md Section 6 pattern):**

- [ ] Add `uuid` dependency to `mollar_client_domain/pubspec.yaml`.
- [ ] Create `ClientCreated extends DomainEvent` with fields: `clientId`, `clientName`, `clientNif`. Override `eventType` → `'ClientCreated'` and `toPayload()`.
- [ ] Create `ClientUpdated extends DomainEvent` with fields: `clientId`, `clientName`.
- [ ] Create `ClientDeleted extends DomainEvent` with field: `clientId`.
- [ ] Export events from `mollar_client_domain` barrel file.
- [ ] Test all three events: field population, `toPayload()` serialization, `eventType` naming.
- [ ] Add `EventBus` constructor param to `CreateClientUseCase`. After successful `_repository.createClient()`, call `_eventBus.publish(ClientCreated(...))`.
- [ ] Add `EventBus` to `UpdateClientUseCase`. Publish `ClientUpdated` on success.
- [ ] Add `EventBus` to `DeleteClientUseCase`. Publish `ClientDeleted` on success.
- [ ] Update DI in `client_injection.dart`: inject `sl<EventBus>()` into all three use cases.
- [ ] Update use case tests: mock `EventBus`, verify `publish()` called with correct event on success, NOT called on failure.
- [ ] `melos run analyze` && `melos run test`.

---

### Branch 4: `refactor/client-ubiquitous-lang`

**Scope:** Verify code names match DDD_RULES.md glossary. Add Spanish documentation comments. Update glossary tracking.

**Tasks:**

- [ ] Verify: `Client`, `SpanishTaxId`, `Province`, `ClientName`, `Email`, `PhoneNumber` all match glossary. No renames needed.
- [ ] Add Spanish doc comments to `Client` entity fields: `/// Correo electrónico del cliente`, `/// Teléfono del cliente`, `/// Nombre del cliente`.
- [ ] Add `/// Correo electrónico` comment to `Email` VO.
- [ ] Add `/// Teléfono` comment to `PhoneNumber` VO.
- [ ] Update DDD_RULES.md: mark `Email`, `PhoneNumber`, `ClientName` as ✅ DONE in Client glossary.
- [ ] `melos run analyze` && `melos run test`.

---

## Completion Criteria

Run the DDD_RULES.md Section 9 compliance checklist for Client context:
- [ ] Ubiquitous Language: all names match glossary
- [ ] Value Objects: `ClientName`, `Email`, `PhoneNumber` replace raw primitives
- [ ] Entity Behavior: `canReceiveInvoice`, `hasCompleteAddress`, `hasContactInfo` on entity
- [ ] Aggregate Boundaries: Client has no children (N/A for boundary check)
- [ ] Domain Events: `ClientCreated`, `ClientUpdated`, `ClientDeleted` published from use cases
- [ ] Events Persisted: EventBus.publish() persists before dispatch (guaranteed by EventBus contract)
- [ ] Domain Services: N/A (skipped per KISS)
- [ ] No Logic Leaks: BLoC only constructs VOs and dispatches use cases
- [ ] Tests Updated: all existing + new behavior/event tests pass
