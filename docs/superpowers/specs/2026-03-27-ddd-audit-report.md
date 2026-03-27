# DDD Audit Report -- Mollar TPV

**Date:** 2026-03-27
**Auditor:** Claude (automated analysis)
**Scope:** All four bounded contexts (Client, Catalog, Invoice, Settings)
**Reference:** `DDD_RULES.md` at project root

---

## Table of Contents

1. [Client Context](#1-client-context)
2. [Catalog Context](#2-catalog-context)
3. [Invoice Context](#3-invoice-context)
4. [Settings Context](#4-settings-context)
5. [Cross-Cutting Concerns (POS)](#5-cross-cutting-concerns-pos)
6. [Summary Table](#6-summary-table)

---

## 1. Client Context

**Packages:** `core/mollar_client_domain/` + `features/feature_client/`

### 1.1 Value Objects

| Field | Current Type | Should Be | File:Line |
|-------|-------------|-----------|-----------|
| `Client.name` | `String` | `ClientName` | `core/mollar_client_domain/lib/src/entities/client.dart:11` |
| `Client.street` | `String?` | Could remain `String?` (no domain validation beyond trim) | `client.dart:12` |
| `Client.postalCode` | `String?` | Consider `PostalCode` (5-digit Spanish format validated in UI) | `client.dart:13` |
| `Client.city` | `String?` | Could remain `String?` | `client.dart:14` |

**Missing value objects per DDD_RULES.md:**
- `Email` -- not even a field on Client entity yet (glossary lists it as `String?` TO CREATE)
- `PhoneNumber` -- not even a field on Client entity yet (glossary lists it as `String?` TO CREATE)
- `ClientName` -- `name` is raw `String`, validated only in use cases

### 1.2 Entity Behavior

**Anemic entity:** `Client` is a pure data class with zero domain methods.

| File:Line | Location | Missing Behavior |
|-----------|----------|-----------------|
| `client.dart:7-17` | `Client` entity | No `const Client._()` private constructor, so methods cannot be added |
| `client.dart:7-17` | `Client` entity | Missing `canReceiveInvoice` getter (DDD_RULES Section 4 example) |
| `client.dart:7-17` | `Client` entity | Missing `hasCompleteAddress` getter (DDD_RULES Section 4 example) |

**Logic in use cases that belongs on entity or value objects:**

| File:Line | Logic | Should Be |
|-----------|-------|-----------|
| `feature_client/.../create_client_use_case.dart:16` | `params.name.trim().isEmpty` check | `ClientName.create()` value object validation |
| `feature_client/.../update_client_use_case.dart:13` | `params.name.trim().isEmpty` check | `ClientName.create()` value object validation |
| `feature_client/.../create_client_use_case.dart:21` | `SpanishTaxId.parse(params.nif)` | Already correct (value object), but `nif` param is raw `String` instead of `SpanishTaxId` |
| `feature_client/.../create_client_use_case.dart:29` | `params.name.trim()` normalization | `ClientName` VO would handle trimming internally |

### 1.3 Aggregate Boundaries

- `Client` is an aggregate root with no children -- **correct**.
- `ClientRepository` manages `Client` only -- **correct**.
- No violation found.

### 1.4 Domain Events

**No domain events exist.** Expected events per DDD_RULES.md:

| Use Case | Should Publish |
|----------|---------------|
| `CreateClientUseCase` | `ClientCreated` |
| `UpdateClientUseCase` | `ClientUpdated` |
| `DeleteClientUseCase` | `ClientDeleted` |

No `DomainEvent` base class, no `EventBus`, no `EventStore` package exists anywhere in the codebase.

### 1.5 Domain Services

No domain services needed for Client context (logic depends on single entity state). **Correct** -- nothing missing.

### 1.6 Logic Leaks

| File:Line | Type | Description |
|-----------|------|-------------|
| `feature_settings/.../business_settings_bloc.dart:48` | BLoC contains NIF validation | `SpanishTaxId.parse(event.nif)` is called in BLoC `_onSave` -- this should be in the use case or handled by a value object |
| `feature_client/.../client_form_dialog.dart:142-150` | UI contains domain validation | `validateSpanishTaxId()` validator function in the form -- acceptable as UI feedback but duplicates domain logic |
| `feature_client/.../client_form_dialog.dart:186-194` | UI contains postal code/province matching | `validatePostalCodeMatchesProvince()` -- business rule in presentation layer |

---

## 2. Catalog Context

**Packages:** `core/mollar_catalog_domain/` + `features/feature_catalog/`

### 2.1 Value Objects

| Field | Current Type | Should Be | File:Line |
|-------|-------------|-----------|-----------|
| `Product.name` | `String` | `ProductName` | `core/mollar_catalog_domain/lib/src/entities/product.dart:14` |
| `Product.ticketName` | `String` | `ProductName` or `TicketName` | `product.dart:15` |
| `Product.pvp` | `double` | `Money` | `product.dart:16` |
| `Category.name` | `String` | `ProductName` or `CategoryName` | `core/mollar_catalog_domain/lib/src/entities/category.dart:13` |
| `Category.color` | `int` | Consider `CategoryColor` (wraps ARGB int) | `category.dart:14` |
| `Product.barcode` | `String?` | Consider `Barcode` VO if validation needed | `product.dart:20` |

**Critical:** `Product.pvp` uses raw `double` for money -- this is explicitly listed as a smell test in DDD_RULES Section 9. The `Money` value object is marked as TO CREATE.

### 2.2 Entity Behavior

**Anemic entities:** Both `Product` and `Category` are pure data classes with zero domain methods.

| File:Line | Location | Missing Behavior |
|-----------|----------|-----------------|
| `product.dart:11-22` | `Product` entity | No `const Product._()` private constructor |
| `product.dart:11-22` | `Product` entity | No domain methods at all |
| `category.dart:10-17` | `Category` entity | No `const Category._()` private constructor |
| `category.dart:10-17` | `Category` entity | No domain methods at all |

**Logic in use cases that belongs on entity or value objects:**

| File:Line | Logic | Should Be |
|-----------|-------|-----------|
| `feature_catalog/.../create_product_use_case.dart:20` | `params.name.trim().isEmpty` | `ProductName.create()` validation |
| `feature_catalog/.../create_product_use_case.dart:25` | `params.pvp <= 0` | `Money.create()` validation (non-negative) or `Price.create()` (positive) |
| `feature_catalog/.../create_product_use_case.dart:31-33` | ticketName fallback to name | Entity behavior: `Product.resolvedTicketName` getter |
| `feature_catalog/.../update_product_use_case.dart:16` | `product.name.trim().isEmpty` | `ProductName.create()` |
| `feature_catalog/.../update_product_use_case.dart:21` | `product.pvp <= 0` | `Money.create()` |
| `feature_catalog/.../update_product_use_case.dart:27-29` | ticketName fallback | Entity behavior |
| `feature_catalog/.../create_category_use_case.dart:17` | `params.name.trim().isEmpty` | `CategoryName.create()` |

### 2.3 Aggregate Boundaries

- `Product` and `Category` are separate aggregate roots -- **correct per DDD_RULES Section 5**.
- Each has its own repository -- **correct**.
- `CategoryRepository.deleteCategory` handles cascade delete of products -- this is a cross-aggregate operation that should arguably be orchestrated by a use case, not the repository interface. The `deleteProducts` flag pushes business logic into the repository contract.

| File:Line | Issue |
|-----------|-------|
| `core/mollar_catalog_domain/lib/src/repositories/category_repository.dart:18-21` | `deleteProducts` flag on `deleteCategory` pushes cross-aggregate orchestration into repository |

### 2.4 Domain Events

**No domain events exist.** Expected events per DDD_RULES.md:

| Use Case | Should Publish |
|----------|---------------|
| `CreateCategoryUseCase` | `CategoryCreated` |
| `UpdateCategoryUseCase` | `CategoryUpdated` |
| `DeleteCategoryUseCase` | `CategoryDeleted` |
| `CreateProductUseCase` | `ProductCreated` |
| `UpdateProductUseCase` | `ProductUpdated` |
| `DeleteProductUseCase` | `ProductDeleted` |

### 2.5 Domain Services

No domain services currently exist. None appear obviously needed (all logic depends on single entity state). **Acceptable.**

### 2.6 Logic Leaks

| File:Line | Type | Description |
|-----------|------|-------------|
| `feature_catalog/.../category_bloc.dart:74-81` | BLoC constructs entity | `_onUpdate` manually constructs a `Category(...)` from event fields -- entity construction logic in presentation layer |

---

## 3. Invoice Context

**Packages:** `core/mollar_invoice_domain/` + `features/feature_invoice/`

### 3.1 Value Objects

| Field | Current Type | Should Be | File:Line |
|-------|-------------|-----------|-----------|
| `Invoice.seriesPrefix` | `String` | `InvoiceSeries` | `core/mollar_invoice_domain/lib/src/entities/invoice.dart:48` |
| `Invoice.totalAmount` | `double` | `Money` | `invoice.dart:53` |
| `Invoice.totalTax` | `double` | `Money` | `invoice.dart:54` |
| `Invoice.currentHash` | `String?` | `InvoiceHash` (or leave as String -- hashes are opaque) | `invoice.dart:61` |
| `Invoice.previousHash` | `String?` | `InvoiceHash` | `invoice.dart:62` |
| `InvoiceLineItem.unitPrice` | `double` | `Money` | `invoice.dart:22` |
| `InvoiceLineItem.description` | `String` | Could remain String (free text) | `invoice.dart:20` |
| `PaymentEntry.amount` | `double` | `Money` | `payment_entry.dart:13` |
| `TaxBreakdown.tipoImpositivo` | `double` | Could remain double (derived from IvaType.rate) | `tax_breakdown.dart:19` |
| `TaxBreakdown.baseImponible` | `double` | `Money` | `tax_breakdown.dart:22` |
| `TaxBreakdown.cuotaIva` | `double` | `Money` | `tax_breakdown.dart:25` |
| `HashChainLink.totalTax` | `double` | `Money` | `invoice_hash_repository.dart:16` |
| `HashChainLink.totalAmount` | `double` | `Money` | `invoice_hash_repository.dart:17` |

**Critical:** The Invoice context has the highest density of raw `double` money fields. Every monetary field must become `Money` per DDD_RULES Section 3.

### 3.2 Entity Behavior

**Partially anemic:** `Invoice` has `displayNumber` and a `@Assert` for rectificativa constraints, and `InvoiceLineItem` has `totalPrice`. But significant domain logic is missing from entities.

| File:Line | Location | Issue |
|-----------|----------|-------|
| `invoice.dart:38-79` | `Invoice` entity | Missing `isFullyPaid` getter (DDD_RULES Section 5 example) |
| `invoice.dart:38-79` | `Invoice` entity | Missing `totalAmount` computed from line items (currently stored as flat value) |
| `invoice.dart:38-79` | `Invoice` entity | Missing `canBeVoided` business rule (currently in `VoidInvoiceUseCase:42`) |
| `invoice.dart:38-79` | `Invoice` entity | Missing `canBeRectified` business rule (currently in `IssueRectificativaUseCase:55`) |
| `invoice.dart:38-79` | `Invoice` entity | Missing `isRectificativa` convenience getter |
| `payment_entry.dart:11-16` | `PaymentEntry` entity | No `const PaymentEntry._()` -- pure data |
| `tax_breakdown.dart:13-27` | `TaxBreakdown` entity | No `const TaxBreakdown._()` -- pure data |

**Logic in use cases that belongs on entity:**

| File:Line | Logic | Should Be |
|-----------|-------|-----------|
| `usecases/void_invoice_use_case.dart:42-46` | `invoice.status != InvoiceStatus.paid` | `Invoice.canBeVoided` getter |
| `usecases/issue_rectificativa_use_case.dart:55-59` | `original.status != InvoiceStatus.paid` | `Invoice.canBeRectified` getter |
| `usecases/issue_rectificativa_use_case.dart:63-64` | `isSimplified` type detection | `Invoice.isSimplified` getter |
| `usecases/issue_rectificativa_use_case.dart:65-67` | rectificativa type derivation | `Invoice.rectificativaType` getter |
| `usecases/issue_rectificativa_use_case.dart:70` | series prefix derivation `'R' + original.seriesPrefix` | `Invoice.rectificativaSeriesPrefix` getter |
| `usecases/process_sale_use_case.dart:26-35` | payment sum vs total validation | `Invoice.isFullyPaid` or a domain method on a Payment collection |
| `usecases/process_sale_use_case.dart:38-49` | card cannot produce change rule | Domain rule that should be on a Payment value object or domain service |
| `usecases/issue_invoice_use_case.dart:51-55` | F2 amount limit check | `Invoice` or `InvoiceSeries` domain rule |
| `usecases/issue_invoice_use_case.dart:59-62` | F1 requires client check | `Invoice` domain rule |

### 3.3 Aggregate Boundaries

**Mostly correct.** `InvoiceRepository` manages Invoice + LineItems + TaxBreakdowns + Payments atomically.

| File:Line | Issue |
|-----------|-------|
| `core/mollar_invoice_domain/lib/src/repositories/invoice_hash_repository.dart:39-48` | `InvoiceHashRepository` is a **separate repository** for hash chain data. This is acceptable as a read-only query repository (not a write repo for a non-root entity), but arguably the hash is part of the Invoice aggregate and should be accessed through `InvoiceRepository`. |

### 3.4 Domain Events

**No domain events exist.** Expected events per DDD_RULES.md:

| Use Case | Should Publish |
|----------|---------------|
| `IssueInvoiceUseCase` / `ProcessSaleUseCase` | `InvoiceIssued` |
| `VoidInvoiceUseCase` | `InvoiceVoided` |
| `IssueRectificativaUseCase` | `RectificativaIssued` |
| (future) payment-after-issuance flow | `PaymentApplied` |

### 3.5 Domain Services

**Existing (correct):**

| Service | File | Assessment |
|---------|------|------------|
| `InvoiceHashService` | `core/mollar_invoice_domain/lib/src/services/invoice_hash_service.dart` | Stateless, pure, `const` constructor -- follows DDD_RULES Section 7 |
| `TaxBreakdownCalculator` | `core/mollar_invoice_domain/lib/src/services/tax_breakdown_calculator.dart` | Stateless, pure, `const` constructor -- follows DDD_RULES Section 7 |
| `InvoiceQrService` | `core/mollar_invoice_domain/lib/src/services/invoice_qr_service.dart` | Stateless, pure (URL has injected base) -- follows DDD_RULES Section 7 |

**Missing domain services:**

| Service | Rationale |
|---------|-----------|
| `GeneratedAtFormatter` (or shared utility) | `_formatGeneratedAt()` is duplicated in 3 use cases: `IssueInvoiceUseCase:35-43`, `VoidInvoiceUseCase:24-31`, `IssueRectificativaUseCase:34-41`. This is pure computation that should be a shared service or utility. |
| `PaymentValidator` | Payment validation logic (sum covers total, card-cannot-produce-change) in `ProcessSaleUseCase:26-49` spans multiple value objects. Could be a domain service. |

### 3.6 Logic Leaks

| File:Line | Type | Description |
|-----------|------|-------------|
| `feature_invoice/.../rectificativa_bloc.dart:127-146` | **BLoC contains business logic** | `_onProceedToConfirm` recomputes `isSimplified`, derives `rectType` and `seriesPrefix`, and runs `TaxBreakdownCalculator.calculate()` -- all domain logic duplicated from `IssueRectificativaUseCase` |
| `feature_invoice/.../rectificativa_bloc.dart:93-101` | **BLoC constructs domain entity** | `_onAdjustmentUpdated` constructs `InvoiceLineItem` with sign-encoded quantity -- domain construction logic |
| `feature_invoice/.../payment_bloc.dart:109-130` | **BLoC contains payment creation logic** | `_onConfirmPressed` decides payment amount based on method (card = total, cash = input) -- business rule |
| `feature_invoice/.../payment_state.dart:40-64` | **State contains business computations** | `canConfirmCash`, `cashChange`, `canConfirmSplit`, `splitChange` are all business rules encoded in presentation state |
| `feature_invoice/.../invoice_detail_bloc.dart:42-47` | **BLoC reads repository directly** | `_onFetchInvoice` calls `_configRepository.getConfig()` directly, bypassing use case pattern |
| `feature_invoice/.../invoice_repository_impl.dart:66-68` | **Repository contains business logic** | Status determination `payments.isEmpty ? InvoiceStatus.issued : InvoiceStatus.paid` -- this is a domain rule |
| `feature_invoice/.../invoice_repository_impl.dart:130-131` | **Repository contains business logic** | Same status determination duplicated in `issueInvoice` return |
| `feature_invoice/.../invoice_repository_impl.dart:297-299` | **Repository contains business logic** | Same status determination duplicated in `issueRectificativa` |
| `feature_invoice/.../invoice_repository_impl.dart:360` | **Repository marks original as corrected** | `updateInvoiceStatus(originalInvoiceId, 'corrected')` -- cross-aggregate mutation in repository |

---

## 4. Settings Context

**Packages:** `core/mollar_business_domain/` + `features/feature_settings/`

### 4.1 Value Objects

| Field | Current Type | Should Be | File:Line |
|-------|-------------|-----------|-----------|
| `BusinessConfig.nombreRazon` | `String` | Consider `BusinessName` (non-empty, max 200 chars) | `core/mollar_business_domain/lib/src/entities/business_config.dart:10` |
| `BusinessConfig.street` | `String` | Could remain String | `business_config.dart:12` |
| `BusinessConfig.postalCode` | `String` | Consider `PostalCode` (5-digit Spanish format) | `business_config.dart:13` |
| `BusinessConfig.city` | `String` | Could remain String | `business_config.dart:14` |
| `BusinessConfig.invoiceSeriesPrefix` | `String` | `InvoiceSeries` | `business_config.dart:17` |
| `BusinessConfig.installationNumber` | `String` | Could remain String (opaque ID) | `business_config.dart:18` |

### 4.2 Entity Behavior

**Anemic entity:** `BusinessConfig` is a pure data class with zero domain methods.

| File:Line | Location | Issue |
|-----------|----------|-------|
| `business_config.dart:7-23` | `BusinessConfig` entity | No `const BusinessConfig._()` private constructor |
| `business_config.dart:7-23` | `BusinessConfig` entity | No domain methods |
| `business_config.dart:7-23` | `BusinessConfig` entity | Missing `formattedAddress` getter (currently assembled in `invoice_repository_impl.dart:436`) |
| `business_config.dart:7-23` | `BusinessConfig` entity | Missing `isComplete` validation getter |

**Logic in BLoC that belongs on entity or value objects:**

| File:Line | Logic | Should Be |
|-----------|-------|-----------|
| `feature_settings/.../business_settings_bloc.dart:26-27` | Software ID/version constants | Should be on `BusinessConfig` entity or factory |
| `feature_settings/.../business_settings_bloc.dart:48` | `SpanishTaxId.parse(event.nif)` NIF validation | Should be in `SaveBusinessConfigUseCase`, not BLoC |
| `feature_settings/.../business_settings_bloc.dart:57-69` | `BusinessConfig` construction from raw strings | Should be in use case with VO validation |

### 4.3 Aggregate Boundaries

- `BusinessConfig` is a singleton aggregate root with no children -- **correct**.
- Single repository -- **correct**.
- No violations.

### 4.4 Domain Events

**No domain events exist.** Expected events per DDD_RULES.md:

| Use Case | Should Publish |
|----------|---------------|
| `SaveBusinessConfigUseCase` (first save) | `BusinessConfigured` |
| `SaveBusinessConfigUseCase` (update) | `BusinessConfigUpdated` |

### 4.5 Domain Services

None exist. None appear needed. **Correct.**

### 4.6 Logic Leaks

| File:Line | Type | Description |
|-----------|------|-------------|
| `feature_settings/.../business_settings_bloc.dart:48-53` | **BLoC validates NIF** | NIF parsing in BLoC instead of use case -- smell test violation per DDD_RULES Section 9 |
| `feature_settings/.../business_settings_bloc.dart:57-69` | **BLoC constructs entity** | `BusinessConfig(...)` assembled from raw strings in BLoC, no validation |
| `feature_settings/.../business_settings_page.dart:176-184` | **UI validates NIF** | `validateSpanishTaxId()` in form validator -- duplicates domain logic |
| `feature_settings/.../business_settings_page.dart:257-273` | **UI validates postal code/province** | `validatePostalCodeMatchesProvince()` -- business rule in UI |
| `feature_settings/.../business_config_repository_impl.dart:63-65` | **Repository contains fallback logic** | Province fallback chain `fromCode ?? fromName ?? values.first` -- data integrity logic leaked into repo |

---

## 5. Cross-Cutting Concerns (POS)

The POS feature (`feature_pos`) is not a bounded context per se, but it orchestrates interactions between Catalog and Invoice contexts. Notable findings:

| File:Line | Type | Description |
|-----------|------|-------------|
| `feature_pos/.../cart_bloc.dart:117-118` | **BLoC contains F2 limit rule** | `state.total > 3000` check duplicates domain rule from `IssueInvoiceUseCase._f2MaxAmount` |
| `feature_pos/.../cart_bloc.dart:166-168` | **BLoC contains F1 requirement message** | Spanish error string hardcoded in BLoC |
| `feature_pos/.../cart_bloc.dart:182-192` | **BLoC constructs domain entity** | `InvoiceLineItem(...)` construction from CartItem in BLoC |
| `feature_pos/.../cart_bloc.dart:194-195` | **BLoC contains invoice type selection rule** | `pendingClientId != null ? InvoiceType.f1 : InvoiceType.f2` -- business rule in presentation |
| `feature_pos/.../cart_state.dart:55-78` | **State contains tax computation** | `subtotal`, `totalTax`, `total`, `taxBreakdown` all duplicate logic from `TaxBreakdownCalculator` |
| `feature_pos/.../cart_item.dart:19-21` | **Entity contains tax computation** | `taxAmount` getter duplicates tax extraction formula that `TaxBreakdownCalculator` handles |

---

## 6. Summary Table

### Violation Counts by Context

| Violation Type | Client | Catalog | Invoice | Settings | POS |
|---------------|--------|---------|---------|----------|-----|
| Missing value objects | 3 | 4 | 10+ | 2 | -- |
| Anemic entities (zero methods) | 1 | 2 | 2 (partial) | 1 | -- |
| Business logic in BLoCs | 0 | 1 | 5 | 3 | 4 |
| Business logic in repositories | 0 | 0 | 4 | 1 | -- |
| Business logic in use cases (should be VO/entity) | 4 | 7 | 9+ | 0 | -- |
| Missing domain events | 3 | 6 | 4 | 2 | -- |
| Missing domain services | 0 | 0 | 2 | 0 | -- |
| Aggregate boundary issues | 0 | 1 | 1 | 0 | -- |

### Priority Rankings

**P0 -- Critical (legal/financial risk):**
1. `Money` value object missing -- raw `double` used for all monetary calculations across Invoice, Catalog, and POS contexts. Risk of floating-point precision errors in tax-compliant financial records.

**P1 -- High (structural DDD violations):**
2. No domain events infrastructure at all -- no `DomainEvent`, `EventBus`, or `EventStore`
3. All 4 entities are anemic (or nearly so) -- domain behavior scattered across use cases and BLoCs
4. `InvoiceSeries` value object missing -- raw strings for series prefix with no validation
5. Business logic leaks in `RectificativaBloc` (duplicates use case logic)
6. Business logic leaks in `BusinessSettingsBloc` (NIF validation, entity construction)
7. Duplicated `_formatGeneratedAt` across 3 use cases

**P2 -- Medium (code quality, DDD compliance):**
8. `ClientName`, `ProductName` value objects missing
9. `Email`, `PhoneNumber` fields missing from Client entity entirely
10. Entity construction in BLoCs (`CategoryBloc._onUpdate`, `CartBloc._onPaymentConfirmed`)
11. Tax computation duplicated in `CartState` and `CartItem` vs `TaxBreakdownCalculator`
12. Invoice status determination logic duplicated in repository impl
13. `CategoryRepository.deleteCategory` has cross-aggregate `deleteProducts` flag

**P3 -- Low (nice-to-have, future improvement):**
14. `PostalCode`, `CategoryColor`, `BusinessName` value objects
15. `InvoiceHashRepository` could be merged into `InvoiceRepository`
16. Province fallback logic in `BusinessConfigRepositoryImpl`

### Recommended Refactoring Order (per DDD_RULES Section 8)

1. **Client** (simplest, becomes reference implementation)
   - `refactor/client-value-objects` -- `ClientName`, `Email`, `PhoneNumber`
   - `refactor/client-aggregates` -- Enrich `Client` entity with domain methods
   - `refactor/client-domain-events` -- `ClientCreated`, `ClientUpdated`, `ClientDeleted`

2. **Catalog** (two aggregate roots)
   - `refactor/catalog-value-objects` -- `ProductName`, `Money` (shared), `CategoryName`
   - `refactor/catalog-aggregates` -- Entity behavior, fix `deleteCategory` boundary
   - `refactor/catalog-domain-events` -- 6 events

3. **Invoice** (most complex, richest domain)
   - `refactor/invoice-value-objects` -- `Money` (heavy usage), `InvoiceSeries`
   - `refactor/invoice-aggregates` -- Rich entity methods (`canBeVoided`, `isFullyPaid`, etc.)
   - `refactor/invoice-domain-events` -- `InvoiceIssued`, `InvoiceVoided`, `RectificativaIssued`, `PaymentApplied`
   - `refactor/invoice-domain-services` -- `GeneratedAtFormatter`, `PaymentValidator`

4. **Settings** (singleton, simplest aggregate)
   - `refactor/settings-value-objects` -- `InvoiceSeries` (shared with Invoice)
   - `refactor/settings-aggregates` -- Entity behavior (`formattedAddress`, `isComplete`)
   - `refactor/settings-domain-events` -- `BusinessConfigured`, `BusinessConfigUpdated`

**Pre-requisite branch:** `refactor/core-money-value-object` -- Create `Money` in `mollar_core` before any context refactoring (used by Catalog, Invoice, POS).

**Pre-requisite branch:** `refactor/core-domain-events-infra` -- Create `DomainEvent` base class, `EventBus` interface, `EventStore` interface in `mollar_core`, and `mollar_event_store` Drift-backed package before any domain events work.
