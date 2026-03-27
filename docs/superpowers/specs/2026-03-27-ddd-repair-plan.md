# DDD Refactor Repair Plan

**Date:** 2026-03-27
**Reference:** `DDD_RULES.md`, `docs/superpowers/specs/2026-03-27-ddd-refactor-design.md`
**Goal:** Systematically refactor all bounded contexts to comply with DDD_RULES.md

---

## Current State Summary

### Violations Found

| Violation | Location | DDD Rule |
|---|---|---|
| `Client.name` is raw `String` | `mollar_client_domain/entities/client.dart` | Rule 3 (Value Objects) |
| `Client` has no `email` or `phone` fields | `mollar_client_domain/entities/client.dart` | Rule 1 (Ubiquitous Language) |
| `Client` entity is anemic (no domain methods) | `mollar_client_domain/entities/client.dart` | Rule 4 (Entities) |
| `Client` entity lacks private named constructor `const Client._()` | `mollar_client_domain/entities/client.dart` | Rule 4.4 |
| Name validation in use case instead of value object | `feature_client/create_client_use_case.dart` L16 | Rule 3.1, 7 (Smell) |
| NIF parsing in use case instead of at entity construction | `feature_client/create_client_use_case.dart` L21 | Rule 3.1 |
| `Product.name` is raw `String` | `mollar_catalog_domain/entities/product.dart` | Rule 3 |
| `Product.pvp` is raw `double` | `mollar_catalog_domain/entities/product.dart` | Rule 3 (Money) |
| Product name/price validation in use case | `feature_catalog/create_product_use_case.dart` L20-29 | Rule 3.1 (Smell) |
| `Category.name` is raw `String` | `mollar_catalog_domain/entities/category.dart` | Rule 3 |
| Category name validation in use case | `feature_catalog/create_category_use_case.dart` L17 | Rule 3.1 (Smell) |
| `Product` entity is anemic | `mollar_catalog_domain/entities/product.dart` | Rule 4 |
| `Category` entity is anemic | `mollar_catalog_domain/entities/category.dart` | Rule 4 |
| `Invoice.seriesPrefix` is raw `String` | `mollar_invoice_domain/entities/invoice.dart` | Rule 3 |
| `Invoice.totalAmount` is raw `double` | `mollar_invoice_domain/entities/invoice.dart` | Rule 3 (Money) |
| `Invoice.totalTax` is raw `double` | `mollar_invoice_domain/entities/invoice.dart` | Rule 3 (Money) |
| `PaymentEntry.amount` is raw `double` | `mollar_invoice_domain/entities/payment_entry.dart` | Rule 3 (Money) |
| `TaxBreakdown` uses raw `double` for monetary fields | `mollar_invoice_domain/entities/tax_breakdown.dart` | Rule 3 (Money) |
| `InvoiceLineItem.unitPrice` is raw `double` | `mollar_invoice_domain/entities/invoice.dart` | Rule 3 (Money) |
| `Invoice` entity lacks computed `isFullyPaid` | `mollar_invoice_domain/entities/invoice.dart` | Rule 5 (Aggregates) |
| `SaleResult.change` is raw `double` | `mollar_invoice_domain/usecases/process_sale_use_case.dart` | Rule 3 (Money) |
| `_formatGeneratedAt` duplicated across 3 use cases | Multiple use cases | Rule 7 (DRY / Domain Service) |
| `RectificativaBloc._onProceedToConfirm` computes series prefix and tax | `feature_invoice/rectificativa_bloc.dart` L126-146 | Rule 9 (No Logic Leaks) |
| `BusinessSettingsBloc._onSave` parses NIF (business logic in BLoC) | `feature_settings/business_settings_bloc.dart` L48 | Rule 9 (No Logic Leaks) |
| No domain events exist anywhere | Entire codebase | Rule 6 |
| No `Money` value object exists | `mollar_core` | Rule 3 |
| No `DomainEvent` base class exists | `mollar_core` | Rule 6 |
| No `EventBus` interface exists | `mollar_core` | Rule 6 |
| No `EventStore` package exists | `core/` | Rule 6.2 |
| `BusinessConfig` entity is anemic | `mollar_business_domain/entities/business_config.dart` | Rule 4 |

---

## Phase 0: Infrastructure (before any context)

**Branch:** `refactor/event-store-infrastructure`

### 0.1 DomainEvent base class in mollar_core

- [ ] Create `core/mollar_core/lib/src/events/domain_event.dart` with abstract `DomainEvent` class (fields: `eventId`, `aggregateId`, `aggregateType`, `occurredAt`, `eventType`, `toPayload()`) -- fulfills DDD Rule 6
- [ ] Create `core/mollar_core/lib/src/events/event_bus.dart` with abstract `EventBus` interface (`publish()`, `on<T>()`, `allEvents`, `replayUndispatched()`) -- fulfills DDD Rule 6.3
- [ ] Export both new files from `core/mollar_core/lib/mollar_core.dart` -- wiring
- [ ] Add `uuid` dependency to `core/mollar_core/pubspec.yaml` (needed for `eventId` generation) -- dependency
- [ ] Create test `core/mollar_core/test/events/domain_event_test.dart` verifying the abstract contract compiles and a concrete test event can be instantiated -- test coverage

### 0.2 Money value object in mollar_core

- [ ] Create `core/mollar_core/lib/src/value_objects/money.dart` with `Money` class: private constructor, `create()` returning `Either<ValidationFailure, Money>`, `fromTrusted()`, `Money.zero`, operator `+`, operator `-`, operator `>=`, `toStringAsFixed(2)`, non-negative validation, 2-decimal precision -- fulfills DDD Rule 3 + Glossary "Dinero"
- [ ] Export from `core/mollar_core/lib/mollar_core.dart` -- wiring
- [ ] Create test `core/mollar_core/test/value_objects/money_test.dart` covering: zero, positive, negative rejection, addition, subtraction, equality, precision, `fromTrusted` -- test coverage

### 0.3 EventStore package

- [ ] Create package directory `core/mollar_event_store/` with `pubspec.yaml` (deps: `drift`, `mollar_core`) -- fulfills DDD Rule 6.2
- [ ] Add `resolution: workspace` to the pubspec -- monorepo convention
- [ ] Add `core/mollar_event_store` to root `pubspec.yaml` workspace list -- monorepo wiring
- [ ] Create `core/mollar_event_store/lib/mollar_event_store.dart` barrel file -- package convention
- [ ] Create `core/mollar_event_store/lib/src/event_store.dart` with abstract `EventStore` interface (`persist()`, `getByAggregate()`, `getUndispatched()`, `markDispatched()`, `getByType()`) -- fulfills DDD Rule 6.2
- [ ] Create `core/mollar_event_store/lib/src/tables/domain_events_table.dart` with Drift `DomainEvents` table (eventId, aggregateType, aggregateId, eventType, payload, occurredAt, dispatched) -- fulfills DDD Rule 6.2
- [ ] Create `core/mollar_event_store/lib/src/stored_event.dart` with `StoredEvent` data class for query results -- data transfer
- [ ] Create `core/mollar_event_store/lib/src/drift_event_store.dart` implementing `EventStore` using a Drift DAO -- persistence implementation
- [ ] Create feature-local database `core/mollar_event_store/lib/src/event_store_database.dart` for testing -- test isolation
- [ ] Create test `core/mollar_event_store/test/drift_event_store_test.dart` covering: persist, retrieve by aggregate, mark dispatched, get undispatched -- test coverage
- [ ] Wire `DomainEvents` table into `app/` `AppDatabase` -- app assembly
- [ ] Run `melos run generate` to generate Drift code -- code generation
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

## Phase 1: Client Context (reference implementation)

### Branch: `refactor/client-value-objects`

#### 1.1 Create ClientName value object

- [ ] Create `core/mollar_client_domain/lib/src/value_objects/client_name.dart` with `ClientName` class: private constructor, `create(String)` returning `Either<ValidationFailure, ClientName>` (non-empty after trim), `fromTrusted()` -- fulfills DDD Rule 3 + Glossary "Nombre del cliente"
- [ ] Create test `core/mollar_client_domain/test/value_objects/client_name_test.dart` covering: empty rejection, whitespace-only rejection, valid creation, trimming, equality -- test coverage

#### 1.2 Create Email value object

- [ ] Create `core/mollar_client_domain/lib/src/value_objects/email.dart` with `Email` class: private constructor, `create(String)` with email regex + lowercase + trim, `fromTrusted()` -- fulfills DDD Rule 3 + Glossary "Correo electronico"
- [ ] Create test `core/mollar_client_domain/test/value_objects/email_test.dart` covering: empty rejection, invalid format rejection, normalization (lowercase, trim), valid creation -- test coverage

#### 1.3 Create PhoneNumber value object

- [ ] Create `core/mollar_client_domain/lib/src/value_objects/phone_number.dart` with `PhoneNumber` class: private constructor, `create(String)` with Spanish phone validation + trim, `fromTrusted()` -- fulfills DDD Rule 3 + Glossary "Telefono"
- [ ] Create test `core/mollar_client_domain/test/value_objects/phone_number_test.dart` covering: empty rejection, invalid format rejection, trimming, valid Spanish numbers -- test coverage

#### 1.4 Update Client entity to use value objects

- [ ] Change `Client.name` from `String` to `ClientName` in `core/mollar_client_domain/lib/src/entities/client.dart` -- fulfills DDD Rule 3.7
- [ ] Add `Email? email` field to `Client` entity -- fulfills Glossary
- [ ] Add `PhoneNumber? phone` field to `Client` entity -- fulfills Glossary
- [ ] Export new value objects from `core/mollar_client_domain/lib/mollar_client_domain.dart` -- wiring
- [ ] Run `melos run generate` to regenerate freezed code for `Client` -- code generation

#### 1.5 Update data layer to map new value objects

- [ ] Add `email` and `phone` columns to `Clients` Drift table in `features/feature_client/lib/src/data/tables/client_tables.dart` -- schema update
- [ ] Update `ClientRepositoryImpl._toDomain()` in `features/feature_client/lib/src/data/repositories/client_repository_impl.dart` to use `ClientName.fromTrusted()`, `Email.fromTrusted()`, `PhoneNumber.fromTrusted()` -- fulfills DDD Rule 3.5
- [ ] Update `ClientRepositoryImpl.createClient()` and `updateClient()` to map `ClientName.value`, `Email.value`, `PhoneNumber.value` to SQL -- data mapping
- [ ] Run `melos run generate` to regenerate Drift code -- code generation

#### 1.6 Update use cases to accept value objects

- [ ] Refactor `CreateClientUseCase` in `features/feature_client/lib/src/domain/usecases/create_client_use_case.dart`: remove manual name validation (L16) and NIF parsing (L21-22). Change `CreateClientParams.name` from `String` to `ClientName`, add `Email?` and `PhoneNumber?` params. The value objects are already validated at creation. -- fulfills DDD Rule 3.1 (remove smell: use case validates)
- [ ] Refactor `UpdateClientUseCase` in `features/feature_client/lib/src/domain/usecases/update_client_use_case.dart`: same changes as Create -- fulfills DDD Rule 3.1
- [ ] Update `ClientBloc` in `features/feature_client/lib/src/presentation/bloc/client_bloc.dart` to construct value objects from raw strings before dispatching to use cases, handling `Left` validation failures as error states -- presentation responsibility
- [ ] Update `ClientEvent` in `features/feature_client/lib/src/presentation/bloc/client_event.dart` to keep raw `String` fields (UI passes strings, BLoC constructs VOs) -- UI interface unchanged
- [ ] Update `ClientFormDialog` in `features/feature_client/lib/src/presentation/widgets/client_form_dialog.dart` to include email and phone fields -- UI update

#### 1.7 Update existing tests

- [ ] Update `core/mollar_client_domain/test/entities/client_test.dart` to construct `Client` with `ClientName`, `Email`, `PhoneNumber` -- test maintenance
- [ ] Update `features/feature_client/test/domain/usecases/create_client_use_case_test.dart` to use value objects in params -- test maintenance
- [ ] Update `features/feature_client/test/domain/usecases/update_client_use_case_test.dart` to use value objects in params -- test maintenance
- [ ] Update `features/feature_client/test/presentation/bloc/client_bloc_test.dart` for new event shapes and VO construction -- test maintenance
- [ ] Update `features/feature_client/test/data/tables/client_tables_test.dart` for new email/phone columns -- test maintenance
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/client-aggregates`

#### 1.8 Enrich Client entity with domain behavior

- [ ] Add private named constructor `const Client._();` to `Client` in `core/mollar_client_domain/lib/src/entities/client.dart` -- fulfills DDD Rule 4.4
- [ ] Add `bool get canReceiveInvoice` getter to `Client`: returns `true` (NIF is required, always valid for invoice) -- fulfills DDD Rule 4.2 (logic on entity, not BLoC)
- [ ] Add `bool get hasCompleteAddress` getter to `Client`: checks street, postalCode, city, province all non-null -- fulfills DDD Rule 4.2
- [ ] Add `bool get hasContactInfo` getter to `Client`: checks email or phone is non-null -- domain behavior
- [ ] Run `melos run generate` to regenerate freezed -- code generation
- [ ] Create test `core/mollar_client_domain/test/entities/client_behavior_test.dart` covering: `canReceiveInvoice`, `hasCompleteAddress` true/false, `hasContactInfo` true/false -- test coverage
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/client-domain-events`

#### 1.9 Define Client domain events

- [ ] Create `core/mollar_client_domain/lib/src/events/client_created.dart` with `ClientCreated extends DomainEvent` (fields: clientId, clientName, clientNif) -- fulfills DDD Rule 6.1 + Events table
- [ ] Create `core/mollar_client_domain/lib/src/events/client_updated.dart` with `ClientUpdated extends DomainEvent` (fields: clientId, clientName) -- fulfills DDD Rule 6.1
- [ ] Create `core/mollar_client_domain/lib/src/events/client_deleted.dart` with `ClientDeleted extends DomainEvent` (fields: clientId) -- fulfills DDD Rule 6.1
- [ ] Export event files from `core/mollar_client_domain/lib/mollar_client_domain.dart` -- wiring
- [ ] Add `uuid` dependency to `core/mollar_client_domain/pubspec.yaml` -- dependency

#### 1.10 Wire events into use cases

- [ ] Add `EventBus` parameter to `CreateClientUseCase` constructor in `features/feature_client/lib/src/domain/usecases/create_client_use_case.dart`. After successful `_repository.createClient()`, call `eventBus.publish(ClientCreated(...))` -- fulfills DDD Rule 6.2 ("use cases publish events")
- [ ] Add `EventBus` parameter to `UpdateClientUseCase` in `features/feature_client/lib/src/domain/usecases/update_client_use_case.dart`. After successful update, publish `ClientUpdated(...)` -- fulfills DDD Rule 6.2
- [ ] Add `EventBus` parameter to `DeleteClientUseCase` in `features/feature_client/lib/src/domain/usecases/delete_client_use_case.dart`. After successful delete, publish `ClientDeleted(...)` -- fulfills DDD Rule 6.2
- [ ] Update DI registration in `features/feature_client/lib/src/di/client_injection.dart` to inject `EventBus` into use cases -- wiring

#### 1.11 Tests for domain events

- [ ] Create test `core/mollar_client_domain/test/events/client_events_test.dart` verifying: event field population, `toPayload()` serialization, `eventType` naming convention -- test coverage
- [ ] Update `features/feature_client/test/domain/usecases/create_client_use_case_test.dart` to verify `ClientCreated` is published after successful creation (mock `EventBus`) -- test coverage
- [ ] Update `features/feature_client/test/domain/usecases/update_client_use_case_test.dart` to verify `ClientUpdated` is published -- test coverage
- [ ] Create `features/feature_client/test/domain/usecases/delete_client_use_case_test.dart` to verify `ClientDeleted` is published -- test coverage (new test file)
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/client-domain-services`

**Assessment:** The Client context does NOT need domain services currently. All business logic is entity-level (address completeness, contact info checks) or use-case-level (CRUD orchestration). No multi-entity pure computation exists.

- [ ] **SKIP** this branch for Client context -- fulfills DDD Rule 7.4 ("when NOT to create one")

---

### Branch: `refactor/client-ubiquitous-lang`

#### 1.12 Rename and document to match glossary

- [ ] Verify all code names match glossary in DDD_RULES.md Section 1 (Client Context table). Current code already uses `Client`, `SpanishTaxId`, `Province` -- no renames needed for existing types -- verification
- [ ] Add Spanish-language doc comments to `Client` entity fields: `/// Correo electronico del cliente`, `/// Telefono del cliente`, `/// Nombre del cliente (Nombre del cliente)` -- fulfills DDD Rule 1 ("Spanish terms in comments encouraged")
- [ ] Add `// Nombre del cliente` comment to `ClientName` value object -- documentation
- [ ] Update DDD_RULES.md Section 1 Client Context glossary: mark `Email`, `PhoneNumber`, `ClientName` as DONE (remove "TO CREATE") -- tracking
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

## Phase 2: Catalog Context

### Branch: `refactor/catalog-value-objects`

#### 2.1 Create ProductName value object

- [ ] Create `core/mollar_catalog_domain/lib/src/value_objects/product_name.dart` with `ProductName` class: private constructor, `create(String)` returning `Either<ValidationFailure, ProductName>` (non-empty after trim), `fromTrusted()` -- fulfills DDD Rule 3 + Glossary "Nombre del producto"
- [ ] Create test `core/mollar_catalog_domain/test/value_objects/product_name_test.dart` covering: empty rejection, whitespace-only rejection, valid creation, trimming, equality -- test coverage

#### 2.2 Update Product entity to use value objects

- [ ] Change `Product.name` from `String` to `ProductName` in `core/mollar_catalog_domain/lib/src/entities/product.dart` -- fulfills DDD Rule 3.7
- [ ] Change `Product.pvp` from `double` to `Money` in `core/mollar_catalog_domain/lib/src/entities/product.dart` -- fulfills DDD Rule 3.7 + Glossary "Precio"
- [ ] Add `mollar_core` dependency (for `Money`) to `core/mollar_catalog_domain/pubspec.yaml` if not already present -- dependency (already present for `IvaType`)
- [ ] Export new value object from `core/mollar_catalog_domain/lib/mollar_catalog_domain.dart` -- wiring
- [ ] Run `melos run generate` to regenerate freezed code for `Product` -- code generation

#### 2.3 Update Category entity (name stays String for now - KISS)

**Assessment:** `Category.name` is a simple non-empty string. Creating a `CategoryName` value object adds overhead with little benefit -- the validation is identical to `ProductName`. Instead, reuse a generic `NonEmptyString` pattern or keep as-is for KISS.

- [ ] **Decision point:** Create a shared `NonEmptyName` value object in `mollar_core` that both `ClientName`, `ProductName`, and Category can use, OR keep `Category.name` as `String` and validate in use case. Recommend: keep as `String` with use-case validation for KISS -- fulfills CLAUDE.md Rule 1 ("warn if over-engineering")

#### 2.4 Update data layer for Product

- [ ] Update `ProductRepositoryImpl` in `features/feature_catalog/lib/src/data/repositories/product_repository_impl.dart` to map `ProductName.fromTrusted()` and `Money.fromTrusted()` from DB records -- fulfills DDD Rule 3.5
- [ ] Update `ProductRepositoryImpl` to map `ProductName.value` and `Money.value` to SQL in create/update -- data mapping
- [ ] Run `melos run generate` to regenerate Drift code if needed -- code generation

#### 2.5 Update Catalog use cases

- [ ] Refactor `CreateProductUseCase` in `features/feature_catalog/lib/src/domain/usecases/create_product_use_case.dart`: remove manual name validation (L20-24) and price validation (L25-29). Change `CreateProductParams.name` to `ProductName`, `pvp` to `Money`. Value objects are pre-validated. -- fulfills DDD Rule 3.1 (remove smell)
- [ ] Refactor `UpdateProductUseCase` in `features/feature_catalog/lib/src/domain/usecases/update_product_use_case.dart`: remove name/price validation (L16-25). Accept `Product` with value object fields. -- fulfills DDD Rule 3.1
- [ ] Update `ProductBloc` in `features/feature_catalog/lib/src/presentation/bloc/product_bloc.dart` to construct `ProductName` and `Money` from raw strings before dispatching to use cases -- presentation responsibility

#### 2.6 Update existing Catalog tests

- [ ] Update `core/mollar_catalog_domain/test/entities/product_test.dart` to construct `Product` with `ProductName` and `Money` -- test maintenance
- [ ] Update `core/mollar_catalog_domain/test/entities/category_test.dart` -- verify still passes (no changes if Category stays `String`) -- test maintenance
- [ ] Update `features/feature_catalog/test/domain/usecases/product_use_cases_test.dart` to use value objects in params -- test maintenance
- [ ] Update `features/feature_catalog/test/domain/usecases/category_use_cases_test.dart` -- verify still passes -- test maintenance
- [ ] Update `features/feature_catalog/test/presentation/bloc/product_bloc_test.dart` for VO construction -- test maintenance
- [ ] Update `features/feature_catalog/test/data/repositories/product_repository_impl_test.dart` for Money/ProductName mapping -- test maintenance
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/catalog-aggregates`

#### 2.7 Enrich Product entity with domain behavior

- [ ] Add private named constructor `const Product._();` to `Product` in `core/mollar_catalog_domain/lib/src/entities/product.dart` -- fulfills DDD Rule 4.4
- [ ] Add `String get effectiveTicketName` getter: returns `ticketName` if non-empty, otherwise `name.value` -- moves logic from `CreateProductUseCase` (L31-33) to entity -- fulfills DDD Rule 4.2
- [ ] Add `bool get hasCategory` getter: returns `categoryId != null` -- domain convenience
- [ ] Add `bool get hasBarcode` getter: returns `barcode != null && barcode!.isNotEmpty` -- domain convenience
- [ ] Run `melos run generate` -- code generation

#### 2.8 Enrich Category entity with domain behavior

- [ ] Add private named constructor `const Category._();` to `Category` in `core/mollar_catalog_domain/lib/src/entities/category.dart` -- fulfills DDD Rule 4.4
- [ ] Run `melos run generate` -- code generation

#### 2.9 Tests for entity behavior

- [ ] Update `core/mollar_catalog_domain/test/entities/product_test.dart` to test `effectiveTicketName`, `hasCategory`, `hasBarcode` -- test coverage
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/catalog-domain-events`

#### 2.10 Define Catalog domain events

- [ ] Create `core/mollar_catalog_domain/lib/src/events/category_created.dart` with `CategoryCreated extends DomainEvent` -- fulfills DDD Rule 6
- [ ] Create `core/mollar_catalog_domain/lib/src/events/category_updated.dart` with `CategoryUpdated extends DomainEvent` -- fulfills DDD Rule 6
- [ ] Create `core/mollar_catalog_domain/lib/src/events/category_deleted.dart` with `CategoryDeleted extends DomainEvent` -- fulfills DDD Rule 6
- [ ] Create `core/mollar_catalog_domain/lib/src/events/product_created.dart` with `ProductCreated extends DomainEvent` -- fulfills DDD Rule 6
- [ ] Create `core/mollar_catalog_domain/lib/src/events/product_updated.dart` with `ProductUpdated extends DomainEvent` -- fulfills DDD Rule 6
- [ ] Create `core/mollar_catalog_domain/lib/src/events/product_deleted.dart` with `ProductDeleted extends DomainEvent` -- fulfills DDD Rule 6
- [ ] Export event files from `core/mollar_catalog_domain/lib/mollar_catalog_domain.dart` -- wiring
- [ ] Add `uuid` dependency to `core/mollar_catalog_domain/pubspec.yaml` -- dependency

#### 2.11 Wire events into Catalog use cases

- [ ] Add `EventBus` parameter to `CreateCategoryUseCase`. After successful create, publish `CategoryCreated` -- fulfills DDD Rule 6.2
- [ ] Add `EventBus` parameter to `UpdateCategoryUseCase`. After successful update, publish `CategoryUpdated` -- fulfills DDD Rule 6.2
- [ ] Add `EventBus` parameter to `DeleteCategoryUseCase`. After successful delete, publish `CategoryDeleted` -- fulfills DDD Rule 6.2
- [ ] Add `EventBus` parameter to `CreateProductUseCase`. After successful create, publish `ProductCreated` -- fulfills DDD Rule 6.2
- [ ] Add `EventBus` parameter to `UpdateProductUseCase`. After successful update, publish `ProductUpdated` -- fulfills DDD Rule 6.2
- [ ] Add `EventBus` parameter to `DeleteProductUseCase`. After successful delete, publish `ProductDeleted` -- fulfills DDD Rule 6.2
- [ ] Update DI in `features/feature_catalog/lib/src/di/catalog_injection.dart` to inject `EventBus` into all use cases -- wiring

#### 2.12 Tests for Catalog domain events

- [ ] Create test `core/mollar_catalog_domain/test/events/catalog_events_test.dart` covering all 6 event classes -- test coverage
- [ ] Update `features/feature_catalog/test/domain/usecases/category_use_cases_test.dart` to verify events are published -- test coverage
- [ ] Update `features/feature_catalog/test/domain/usecases/product_use_cases_test.dart` to verify events are published -- test coverage
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/catalog-domain-services`

**Assessment:** The Catalog context does NOT need domain services. Product pricing is a single-entity concern. Tax computation is in Invoice context.

- [ ] **SKIP** this branch for Catalog context -- fulfills DDD Rule 7.4

---

### Branch: `refactor/catalog-ubiquitous-lang`

#### 2.13 Rename and document

- [ ] Verify all code names match glossary. Current: `Product`, `Category`, `IvaType` all match. -- verification
- [ ] Mark `ProductName` as DONE in DDD_RULES.md glossary -- tracking
- [ ] Add Spanish doc comments to `Product` fields: `/// Precio de Venta al Publico`, `/// Tipo de IVA aplicable` -- documentation
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

## Phase 3: Invoice Context

### Branch: `refactor/invoice-value-objects`

#### 3.1 Create InvoiceSeries value object

- [ ] Create `core/mollar_invoice_domain/lib/src/value_objects/invoice_series.dart` with `InvoiceSeries` class: private constructor, `create(String)` returning `Either<ValidationFailure, InvoiceSeries>` (non-empty, uppercase, alphanumeric), `fromTrusted()` -- fulfills DDD Rule 3 + Glossary "Serie"
- [ ] Create test `core/mollar_invoice_domain/test/value_objects/invoice_series_test.dart` covering: empty rejection, special chars rejection, lowercase normalization, valid creation -- test coverage

#### 3.2 Replace raw doubles with Money in Invoice aggregate

- [ ] Change `Invoice.totalAmount` from `double` to `Money` in `core/mollar_invoice_domain/lib/src/entities/invoice.dart` -- fulfills DDD Rule 3.7
- [ ] Change `Invoice.totalTax` from `double` to `Money` -- fulfills DDD Rule 3.7
- [ ] Change `Invoice.seriesPrefix` from `String` to `InvoiceSeries` -- fulfills DDD Rule 3.7
- [ ] Change `InvoiceLineItem.unitPrice` from `double` to `Money` -- fulfills DDD Rule 3.7
- [ ] Change `InvoiceLineItem.totalPrice` return type from `double` to `Money` -- consistency
- [ ] Change `PaymentEntry.amount` from `double` to `Money` in `core/mollar_invoice_domain/lib/src/entities/payment_entry.dart` -- fulfills DDD Rule 3.7
- [ ] Change `TaxBreakdown.baseImponible` from `double` to `Money` in `core/mollar_invoice_domain/lib/src/entities/tax_breakdown.dart` -- fulfills DDD Rule 3.7
- [ ] Change `TaxBreakdown.cuotaIva` from `double` to `Money` -- fulfills DDD Rule 3.7
- [ ] Export `InvoiceSeries` from `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart` -- wiring
- [ ] Run `melos run generate` to regenerate all freezed code -- code generation

#### 3.3 Update Invoice domain services for Money

- [ ] Update `TaxBreakdownCalculator` in `core/mollar_invoice_domain/lib/src/services/tax_breakdown_calculator.dart` to use `Money` internally and in `TaxBreakdownResult` -- consistency
- [ ] Update `InvoiceHashService` in `core/mollar_invoice_domain/lib/src/services/invoice_hash_service.dart`: parameters `totalTax` and `totalAmount` become `Money`, use `money.value.toStringAsFixed(2)` for hash input -- consistency
- [ ] Update `InvoiceQrService` in `core/mollar_invoice_domain/lib/src/services/invoice_qr_service.dart`: `totalAmount` parameter becomes `Money` -- consistency
- [ ] Change `SaleResult.change` from `double` to `Money` in `core/mollar_invoice_domain/lib/src/usecases/process_sale_use_case.dart` -- fulfills DDD Rule 3.7
- [ ] Change `HashChainLink.totalTax` and `totalAmount` from `double` to `Money` in `core/mollar_invoice_domain/lib/src/repositories/invoice_hash_repository.dart` -- consistency

#### 3.4 Update Invoice repository interface

- [ ] Update `InvoiceRepository.issueInvoice()` signature: `totalAmount` and `totalTax` become `Money`, `seriesPrefix` becomes `InvoiceSeries` -- interface alignment
- [ ] Update `InvoiceRepository.issueRectificativa()` signature: same Money/InvoiceSeries changes -- interface alignment
- [ ] Update `InvoiceRepository.getLastInvoiceTimestamp()` parameter from `String` to `InvoiceSeries` -- interface alignment

#### 3.5 Update Invoice use cases for Money/InvoiceSeries

- [ ] Update `IssueInvoiceUseCase` in `core/mollar_invoice_domain/lib/src/usecases/issue_invoice_use_case.dart`: `_f2MaxAmount` becomes `Money`, comparison uses `Money.>=` -- consistency
- [ ] Update `ProcessSaleUseCase` in `core/mollar_invoice_domain/lib/src/usecases/process_sale_use_case.dart`: payment sum and total become `Money` -- consistency
- [ ] Update `IssueRectificativaUseCase` in `core/mollar_invoice_domain/lib/src/usecases/issue_rectificativa_use_case.dart`: amount checks become `Money` -- consistency
- [ ] Update `VoidInvoiceUseCase` -- minimal changes (no monetary fields used directly) -- consistency

#### 3.6 Update Invoice data layer

- [ ] Update `InvoiceRepositoryImpl` in `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart` to map `Money.fromTrusted()` and `InvoiceSeries.fromTrusted()` from DB records -- fulfills DDD Rule 3.5
- [ ] Update `InvoiceRepositoryImpl` to map `Money.value` and `InvoiceSeries.value` to SQL in write operations -- data mapping
- [ ] Update `InvoiceHashRepositoryImpl` in `features/feature_invoice/lib/src/data/repositories/invoice_hash_repository_impl.dart` for `Money` in `HashChainLink` -- data mapping

#### 3.7 Update Invoice tests

- [ ] Update `core/mollar_invoice_domain/test/services/tax_breakdown_calculator_test.dart` for `Money` types -- test maintenance
- [ ] Update `core/mollar_invoice_domain/test/services/invoice_hash_service_test.dart` for `Money` params -- test maintenance
- [ ] Update `core/mollar_invoice_domain/test/services/invoice_qr_service_test.dart` for `Money` params -- test maintenance
- [ ] Update `core/mollar_invoice_domain/test/usecases/issue_invoice_use_case_test.dart` for `Money`/`InvoiceSeries` -- test maintenance
- [ ] Update `core/mollar_invoice_domain/test/usecases/issue_rectificativa_use_case_test.dart` for `Money` -- test maintenance
- [ ] Update `core/mollar_invoice_domain/test/usecases/process_sale_use_case_test.dart` for `Money` -- test maintenance
- [ ] Update `core/mollar_invoice_domain/test/usecases/void_invoice_use_case_test.dart` -- test maintenance
- [ ] Update `core/mollar_invoice_domain/test/usecases/verify_hash_chain_use_case_test.dart` for `Money` -- test maintenance
- [ ] Update `features/feature_invoice/test/` all test files that construct `Invoice`, `PaymentEntry`, `TaxBreakdown` -- test maintenance
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/invoice-aggregates`

#### 3.8 Enrich Invoice aggregate root with domain behavior

- [ ] Verify `Invoice` already has private named constructor `const Invoice._()` -- already present at line 66 -- verification
- [ ] Add `Money get totalAmount` computed getter: `lineItems.fold(Money.zero, (sum, item) => sum + item.totalPrice)` to `Invoice` entity -- fulfills DDD Rule 5 (aggregate invariant). NOTE: This replaces the stored `totalAmount` field with a computed value OR exists alongside it as a validation check. **Decision point:** keep stored `totalAmount` for hash determinism but add `Money get computedTotal` for validation.
- [ ] Add `bool get isFullyPaid` getter: `payments.fold(Money.zero, (sum, p) => sum + p.amount) >= totalAmount` -- fulfills DDD Rule 5 (aggregate invariant from DDD_RULES.md example)
- [ ] Add `Money get totalPaid` getter: sum of payment amounts -- domain convenience
- [ ] Add `Money get remainingBalance` getter: `totalAmount - totalPaid` -- domain convenience
- [ ] Add `bool get isRectificativa` getter: `invoiceType == InvoiceType.r1 || invoiceType == InvoiceType.r5` -- domain behavior (replaces repeated checks in use cases)
- [ ] Add `bool get isSimplified` getter: `invoiceType == InvoiceType.f2 || invoiceType == InvoiceType.r5` -- domain behavior (replaces repeated checks in RectificativaBloc L128-130 and IssueRectificativaUseCase L63-64)
- [ ] Add `bool get canBeVoided` getter: `status == InvoiceStatus.paid` -- domain behavior (replaces check in VoidInvoiceUseCase L42)
- [ ] Add `bool get canBeRectified` getter: `status == InvoiceStatus.paid` -- domain behavior (replaces check in IssueRectificativaUseCase L55)
- [ ] Add `InvoiceType get rectificativaType` getter: `isSimplified ? InvoiceType.r5 : InvoiceType.r1` -- domain behavior (replaces RectificativaBloc L131-133 and IssueRectificativaUseCase L65-67)

#### 3.9 Move business logic from BLoC to entity

- [ ] Refactor `RectificativaBloc._onProceedToConfirm()` in `features/feature_invoice/lib/src/presentation/bloc/rectificativa_bloc.dart` (L126-146): remove inline series prefix computation (`'R${original.seriesPrefix}'`) and rectType detection -- use `original.rectificativaType` and construct `InvoiceSeries` from `'R' + original.seriesPrefix.value` -- fulfills DDD Rule 9 (no logic leaks to BLoC)
- [ ] Refactor `RectificativaBloc._onProceedToConfirm()`: remove inline `TaxBreakdownCalculator` instantiation and computation (L136-137) -- this preview computation can stay in BLoC as it is a UI concern (showing totals before confirm), OR move to a use case. **Decision:** keep in BLoC as presentation-only preview. -- assessment
- [ ] Refactor `IssueRectificativaUseCase` to use `original.isSimplified`, `original.rectificativaType`, `original.canBeRectified` instead of inline checks -- fulfills DDD Rule 4.2
- [ ] Refactor `VoidInvoiceUseCase` to use `invoice.canBeVoided` instead of inline status check -- fulfills DDD Rule 4.2

#### 3.10 Tests for Invoice aggregate behavior

- [ ] Create test `core/mollar_invoice_domain/test/entities/invoice_behavior_test.dart` covering: `isFullyPaid`, `totalPaid`, `remainingBalance`, `isRectificativa`, `isSimplified`, `canBeVoided`, `canBeRectified`, `rectificativaType`, `computedTotal` -- test coverage
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/invoice-domain-events`

#### 3.11 Define Invoice domain events

- [ ] Create `core/mollar_invoice_domain/lib/src/events/invoice_issued.dart` with `InvoiceIssued extends DomainEvent` (fields: invoiceId, seriesPrefix, invoiceType, totalAmount, clientId) -- fulfills DDD Rule 6
- [ ] Create `core/mollar_invoice_domain/lib/src/events/invoice_voided.dart` with `InvoiceVoided extends DomainEvent` (fields: invoiceId, anulacionHash) -- fulfills DDD Rule 6
- [ ] Create `core/mollar_invoice_domain/lib/src/events/rectificativa_issued.dart` with `RectificativaIssued extends DomainEvent` (fields: rectificativaId, originalInvoiceId, correctionMethod) -- fulfills DDD Rule 6
- [ ] Create `core/mollar_invoice_domain/lib/src/events/payment_applied.dart` with `PaymentApplied extends DomainEvent` (fields: invoiceId, paymentMethod, amount) -- fulfills DDD Rule 6
- [ ] Export event files from `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart` -- wiring

#### 3.12 Wire events into Invoice use cases

- [ ] Add `EventBus` parameter to `IssueInvoiceUseCase`. After successful issue, publish `InvoiceIssued` -- fulfills DDD Rule 6.2
- [ ] Add `EventBus` parameter to `ProcessSaleUseCase`. After successful sale, publish `InvoiceIssued` + `PaymentApplied` for each payment entry -- fulfills DDD Rule 6.2
- [ ] Add `EventBus` parameter to `VoidInvoiceUseCase`. After successful void, publish `InvoiceVoided` -- fulfills DDD Rule 6.2
- [ ] Add `EventBus` parameter to `IssueRectificativaUseCase`. After successful issue, publish `RectificativaIssued` -- fulfills DDD Rule 6.2
- [ ] Update DI in `features/feature_invoice/lib/src/di/invoice_injection.dart` to inject `EventBus` -- wiring

#### 3.13 Tests for Invoice domain events

- [ ] Create test `core/mollar_invoice_domain/test/events/invoice_events_test.dart` covering all 4 event classes -- test coverage
- [ ] Update `core/mollar_invoice_domain/test/usecases/issue_invoice_use_case_test.dart` to verify `InvoiceIssued` is published -- test coverage
- [ ] Update `core/mollar_invoice_domain/test/usecases/process_sale_use_case_test.dart` to verify events published -- test coverage
- [ ] Update `core/mollar_invoice_domain/test/usecases/void_invoice_use_case_test.dart` to verify `InvoiceVoided` published -- test coverage
- [ ] Update `core/mollar_invoice_domain/test/usecases/issue_rectificativa_use_case_test.dart` to verify `RectificativaIssued` published -- test coverage
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/invoice-domain-services`

#### 3.14 Formalize and clean up existing domain services

**Assessment:** Three domain services already exist and follow the pattern well. The main cleanup is extracting duplicated `_formatGeneratedAt` into a shared utility.

- [ ] Create `core/mollar_invoice_domain/lib/src/services/verifactu_timestamp.dart` with `VerifactuTimestamp` class containing a static `format(DateTime)` method that produces the ISO 8601 + timezone offset string -- fulfills DDD Rule 7 (DRY) + removes duplication from `IssueInvoiceUseCase` L35-43, `VoidInvoiceUseCase` L24-31, `IssueRectificativaUseCase` L34-41
- [ ] Refactor `IssueInvoiceUseCase`: remove `_formatGeneratedAt`, use `VerifactuTimestamp.format()` -- DRY
- [ ] Refactor `VoidInvoiceUseCase`: remove `_formatGeneratedAt`, use `VerifactuTimestamp.format()` -- DRY
- [ ] Refactor `IssueRectificativaUseCase`: remove `_formatGeneratedAt`, use `VerifactuTimestamp.format()` -- DRY
- [ ] Export from `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart` -- wiring
- [ ] Verify `InvoiceHashService` is registered as `const` singleton in DI -- DDD Rule 7.5
- [ ] Verify `TaxBreakdownCalculator` is registered as `const` singleton in DI -- DDD Rule 7.5
- [ ] Verify `InvoiceQrService` is registered as `const` singleton in DI -- DDD Rule 7.5
- [ ] Create test `core/mollar_invoice_domain/test/services/verifactu_timestamp_test.dart` covering: format output, timezone offset, ISO 8601 compliance -- test coverage
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/invoice-ubiquitous-lang`

#### 3.15 Rename and document

- [ ] Verify all code names match glossary: `Invoice`, `InvoiceLineItem`, `TaxBreakdown`, `PaymentEntry`, `InvoiceHash`, `Rectificativa`, `VoidedInvoice`, `InvoiceSeries` -- verification
- [ ] Mark `InvoiceSeries` as DONE in DDD_RULES.md glossary -- tracking
- [ ] Add Spanish doc comments: `/// Desglose fiscal por tipo de IVA` on `TaxBreakdown`, `/// Huella SHA-256 de la cadena Verifactu` on hash fields, `/// Factura rectificativa` on rectificativa-related types -- documentation
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

## Phase 4: Settings Context

### Branch: `refactor/settings-value-objects`

#### 4.1 Assessment of value objects needed

**Assessment:** `BusinessConfig` already uses `SpanishTaxId` (value object) and `Province` (value object). The `invoiceSeriesPrefix` field is a raw `String` that should become `InvoiceSeries` (created in Phase 3). Other string fields (`street`, `postalCode`, `city`, `nombreRazon`) are free-text with minimal validation -- creating value objects for each would be over-engineering per KISS principle.

- [ ] Change `BusinessConfig.invoiceSeriesPrefix` from `String` to `InvoiceSeries` in `core/mollar_business_domain/lib/src/entities/business_config.dart` -- fulfills DDD Rule 3.7 (reuses value object from Phase 3)
- [ ] Add `mollar_invoice_domain` dependency to `core/mollar_business_domain/pubspec.yaml` for `InvoiceSeries`. **Wait** -- this creates a circular dependency (invoice_domain depends on business_domain). **Alternative:** Move `InvoiceSeries` to `mollar_core` since it is used by multiple contexts. -- architecture decision
- [ ] **Decision:** Move `InvoiceSeries` value object to `core/mollar_core/lib/src/value_objects/invoice_series.dart` instead of keeping it in `mollar_invoice_domain`. Both `mollar_business_domain` and `mollar_invoice_domain` depend on `mollar_core`. -- dependency rule compliance
- [ ] Run `melos run generate` -- code generation

#### 4.2 Update data layer

- [ ] Update `BusinessConfigRepositoryImpl` in `features/feature_settings/lib/src/data/repositories/business_config_repository_impl.dart` to map `InvoiceSeries.fromTrusted()` from DB -- fulfills DDD Rule 3.5
- [ ] Update write operations to use `InvoiceSeries.value` -- data mapping

#### 4.3 Move NIF validation from BLoC to use case

- [ ] Refactor `SaveBusinessConfigUseCase` in `features/feature_settings/lib/src/domain/usecases/save_business_config_use_case.dart`: accept raw params (nif as `String`, etc.), parse NIF and construct `BusinessConfig` inside the use case. Currently the BLoC does this at L48-69. -- fulfills DDD Rule 9 (no logic leaks to BLoC)
- [ ] Create `SaveBusinessConfigParams` class with raw `String` fields instead of accepting `BusinessConfig` directly -- cleaner API
- [ ] Refactor `BusinessSettingsBloc._onSave()` in `features/feature_settings/lib/src/presentation/bloc/business_settings_bloc.dart`: remove NIF parsing (L48-54) and `BusinessConfig` construction (L57-69). Simply dispatch params to use case. -- fulfills DDD Rule 9

#### 4.4 Update tests

- [ ] Update `core/mollar_business_domain/test/entities/business_config_test.dart` for `InvoiceSeries` field -- test maintenance
- [ ] Update `features/feature_settings/test/domain/usecases/save_business_config_use_case_test.dart` for new params structure and NIF validation -- test maintenance
- [ ] Update `features/feature_settings/test/presentation/bloc/business_settings_bloc_test.dart` for simplified BLoC logic -- test maintenance
- [ ] Update `features/feature_settings/test/data/tables/business_config_tables_test.dart` if schema changes -- test maintenance
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/settings-aggregates`

#### 4.5 Enrich BusinessConfig entity

- [ ] Add private named constructor `const BusinessConfig._();` to `BusinessConfig` in `core/mollar_business_domain/lib/src/entities/business_config.dart` -- fulfills DDD Rule 4.4
- [ ] Add `bool get isComplete` getter: checks all required fields are non-empty -- domain behavior (used by onboarding guard)
- [ ] Add `String get fullAddress` getter: combines street, postalCode, city, province into formatted address string -- domain convenience
- [ ] Run `melos run generate` -- code generation
- [ ] Create test `core/mollar_business_domain/test/entities/business_config_behavior_test.dart` covering `isComplete` and `fullAddress` -- test coverage
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/settings-domain-events`

#### 4.6 Define Settings domain events

- [ ] Create `core/mollar_business_domain/lib/src/events/business_configured.dart` with `BusinessConfigured extends DomainEvent` (fields: nif, nombreRazon) -- fulfills DDD Rule 6 (first-time setup)
- [ ] Create `core/mollar_business_domain/lib/src/events/business_config_updated.dart` with `BusinessConfigUpdated extends DomainEvent` (fields: nif) -- fulfills DDD Rule 6
- [ ] Export event files from `core/mollar_business_domain/lib/mollar_business_domain.dart` -- wiring
- [ ] Add `uuid` dependency to `core/mollar_business_domain/pubspec.yaml` -- dependency

#### 4.7 Wire events into Settings use cases

- [ ] Add `EventBus` parameter to `SaveBusinessConfigUseCase`. After successful save, check if first-time (was null) and publish `BusinessConfigured` or `BusinessConfigUpdated` -- fulfills DDD Rule 6.2
- [ ] Update DI in `features/feature_settings/lib/src/di/settings_injection.dart` to inject `EventBus` -- wiring

#### 4.8 Tests for Settings domain events

- [ ] Create test `core/mollar_business_domain/test/events/settings_events_test.dart` covering both event classes -- test coverage
- [ ] Update `features/feature_settings/test/domain/usecases/save_business_config_use_case_test.dart` to verify event publishing -- test coverage
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

### Branch: `refactor/settings-domain-services`

**Assessment:** The Settings context does NOT need domain services. It is a singleton CRUD aggregate with no multi-entity logic.

- [ ] **SKIP** this branch for Settings context -- fulfills DDD Rule 7.4

---

### Branch: `refactor/settings-ubiquitous-lang`

#### 4.9 Rename and document

- [ ] Verify code names match glossary: `BusinessConfig` matches "Configuracion del negocio" -- verification
- [ ] Add Spanish doc comments: `/// NIF/CIF del negocio emisor`, `/// Nombre o razon social`, `/// Serie para numeracion de facturas` -- documentation
- [ ] Run `melos run analyze` and `melos run test` -- CI gate

---

## Phase 5: Final Wiring (app/ package)

### Branch: `refactor/app-event-bus-wiring`

#### 5.1 Implement EventBus in app/

- [ ] Create `app/lib/src/events/persistent_event_bus.dart` implementing `EventBus` interface: injects `EventStore`, `publish()` persists then broadcasts via `StreamController`, `replayUndispatched()` reads from store and re-broadcasts -- fulfills DDD Rule 6.1 ("persist before dispatch")
- [ ] Register `PersistentEventBus` as lazy singleton in app DI (`app/lib/src/di/`) -- wiring
- [ ] Call `eventBus.replayUndispatched()` during app initialization (after database open) -- crash recovery
- [ ] Create test `app/test/events/persistent_event_bus_test.dart` covering: persist-then-dispatch order, replay after simulated crash, stream subscriptions -- test coverage
- [ ] Run full `melos run analyze` and `melos run test` across all packages -- final CI gate

---

## Summary: Branch Execution Order

```
1.  refactor/event-store-infrastructure     (Phase 0)
2.  refactor/client-value-objects            (Phase 1)
3.  refactor/client-aggregates               (Phase 1)
4.  refactor/client-domain-events            (Phase 1)
5.  refactor/client-ubiquitous-lang          (Phase 1)
6.  refactor/catalog-value-objects           (Phase 2)
7.  refactor/catalog-aggregates              (Phase 2)
8.  refactor/catalog-domain-events           (Phase 2)
9.  refactor/catalog-ubiquitous-lang         (Phase 2)
10. refactor/invoice-value-objects           (Phase 3)
11. refactor/invoice-aggregates              (Phase 3)
12. refactor/invoice-domain-events           (Phase 3)
13. refactor/invoice-domain-services         (Phase 3)
14. refactor/invoice-ubiquitous-lang         (Phase 3)
15. refactor/settings-value-objects          (Phase 4)
16. refactor/settings-aggregates             (Phase 4)
17. refactor/settings-domain-events          (Phase 4)
18. refactor/settings-ubiquitous-lang        (Phase 4)
19. refactor/app-event-bus-wiring            (Phase 5)
```

**Total branches:** 19 (3 skipped: client-domain-services, catalog-domain-services, settings-domain-services)

**Estimated effort per branch:** 1-2 hours each, as per DDD_RULES.md Section 8

---

## Architecture Decision Log

### AD-1: InvoiceSeries location
**Decision:** Move `InvoiceSeries` to `mollar_core` instead of `mollar_invoice_domain`.
**Reason:** Both `mollar_business_domain` (for `BusinessConfig.invoiceSeriesPrefix`) and `mollar_invoice_domain` need it. Placing it in `mollar_core` respects the dependency rule: `core/* -> core/mollar_core`.

### AD-2: Category.name stays as String
**Decision:** Do not create a `CategoryName` value object.
**Reason:** KISS principle (CLAUDE.md Rule 1). The validation is trivial (non-empty trim) and identical to other name VOs. Over-abstracting adds no safety benefit for a display-only label.

### AD-3: Stored vs computed totalAmount on Invoice
**Decision:** Keep `totalAmount` as a stored field (needed for deterministic hash computation) but add `computedTotal` as a validation getter.
**Reason:** The SHA-256 hash chain requires the exact stored value. Replacing it with a computed property would break hash verification if floating-point accumulation differs.

### AD-4: PaymentBloc business logic
**Decision:** Keep payment entry logic (numpad, split mode, change calculation) in `PaymentBloc` rather than moving to a domain service.
**Reason:** This logic is presentation-specific (numpad digit entry, input formatting) and does not represent a domain concept. The real business validation (payment covers total) already lives in `ProcessSaleUseCase`.

### AD-5: RectificativaBloc preview computation
**Decision:** Keep `TaxBreakdownCalculator` usage in `RectificativaBloc._onProceedToConfirm()` for preview display.
**Reason:** This is a UI concern (showing the user what the totals will be before confirming). The real computation and validation happens in `IssueRectificativaUseCase`. Removing it would require a separate "preview" use case, which adds complexity without safety benefit.
