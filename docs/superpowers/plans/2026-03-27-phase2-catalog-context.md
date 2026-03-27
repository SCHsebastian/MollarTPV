# Phase 2: Catalog Context — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Refactor the Catalog bounded context following the Client reference implementation. Apply value objects (`ProductName`, `Money`), entity behavior, 6 domain events, and ubiquitous language.

**Architecture:** Catalog has two aggregate roots (`Product`, `Category`) with no children. `Product.pvp` migrates from raw `double` to `Money`. `Category.name` stays `String` per KISS principle (AD-2 in repair plan).

**Tech Stack:** Dart 3.11, fpdart 1.1, freezed, flutter_bloc, mocktail, bloc_test, drift

**Prerequisite:** Phase 0 + Phase 1 merged.

**Reference:** `DDD_RULES.md` Sections 1 (Catalog glossary), 3-6

---

## Branches (4 total)

### Branch 1: `refactor/catalog-value-objects`

**Scope:** Create `ProductName` VO. Migrate `Product.pvp` from `double` to `Money`. Update data layer, use cases, BLoC, tests.

**Tasks:**
- [ ] Create `ProductName` VO in `mollar_catalog_domain/lib/src/value_objects/` — same pattern as `ClientName`. `create(String)` → Either, non-empty after trim, `fromTrusted()`.
- [ ] Test `ProductName`: empty rejection, whitespace rejection, valid creation, trimming, equality.
- [ ] Change `Product.name` from `String` to `ProductName`.
- [ ] Change `Product.pvp` from `double` to `Money`.
- [ ] Export `ProductName` from `mollar_catalog_domain` barrel.
- [ ] Run `melos run generate`.
- [ ] Update `ProductRepositoryImpl`: map `ProductName.fromTrusted()` and `Money.fromTrusted()` from DB; extract `.value` for writes.
- [ ] Refactor `CreateProductUseCase`: remove manual name validation (L20-24) and price validation (L25-29). Accept `ProductName` and `Money` in params.
- [ ] Refactor `UpdateProductUseCase`: same changes.
- [ ] Update `ProductBloc`: construct `ProductName` and `Money` from raw strings before dispatching.
- [ ] **KISS decision:** `Category.name` stays `String`. Validation stays in use case.
- [ ] Update all Catalog tests for new types.
- [ ] `melos run analyze` && `melos run test`.

---

### Branch 2: `refactor/catalog-aggregates`

**Scope:** Enrich `Product` and `Category` entities with domain behavior.

**Tasks:**
- [ ] Add `const Product._();` private named constructor.
- [ ] Add `String get effectiveTicketName` → returns `ticketName` if non-empty, otherwise `name.value`. Moves logic from `CreateProductUseCase` L31-33.
- [ ] Add `bool get hasCategory` → `categoryId != null`.
- [ ] Add `bool get hasBarcode` → `barcode != null && barcode!.isNotEmpty`.
- [ ] Add `const Category._();` private named constructor.
- [ ] Run `melos run generate`.
- [ ] Test `effectiveTicketName`, `hasCategory`, `hasBarcode`.
- [ ] `melos run analyze` && `melos run test`.

---

### Branch 3: `refactor/catalog-domain-events`

**Scope:** Define 6 domain events. Wire into all Catalog use cases.

**Events:**
- `CategoryCreated`, `CategoryUpdated`, `CategoryDeleted`
- `ProductCreated`, `ProductUpdated`, `ProductDeleted`

**Tasks:**
- [ ] Add `uuid` dependency to `mollar_catalog_domain/pubspec.yaml`.
- [ ] Create all 6 event classes extending `DomainEvent` in `mollar_catalog_domain/lib/src/events/`.
- [ ] Export from barrel.
- [ ] Test all 6: field population, `toPayload()`, `eventType`.
- [ ] Add `EventBus` to all 6 Catalog use cases (3 Category + 3 Product). Publish after success.
- [ ] Update DI in `catalog_injection.dart`: inject `EventBus`.
- [ ] Update use case tests: verify event publishing.
- [ ] `melos run analyze` && `melos run test`.

---

### Branch 4: `refactor/catalog-ubiquitous-lang`

**Tasks:**
- [ ] Verify code names: `Product`, `Category`, `IvaType`, `ProductName` match glossary.
- [ ] Add Spanish doc comments: `/// Precio de Venta al Público (PVP)` on `Product.pvp`, `/// Tipo de IVA aplicable` on `Product.ivaType`.
- [ ] Mark `ProductName` as ✅ DONE in DDD_RULES.md.
- [ ] `melos run analyze` && `melos run test`.
