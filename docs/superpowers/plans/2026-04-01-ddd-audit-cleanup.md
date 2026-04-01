# DDD Audit Cleanup — Missing VOs + Sealed State Migration

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix all DDD compliance gaps found during the audit of Phases 1–4: missing value objects, duplicated validation enums, raw primitives, and sealed-class BLoC states.

**Architecture:** Two parallel batches. Batch 1 creates missing VOs and migrates entity fields (domain layer). Batch 2 converts sealed BLoC states to single Equatable data classes (presentation layer). Each batch contains 3 independent tasks that can run in parallel worktrees.

**Tech Stack:** Flutter, Dart, freezed, fpdart, bloc, equatable, drift, mocktail, bloc_test

---

## Batch 1 — Value Object Creation & Primitive Migration (PARALLEL)

Three independent tasks touching different packages. No shared state.

### Task 1A: Catalog VOs (CategoryName, ComplementName, Money on Complement)

**Packages:** `core/mollar_catalog_domain`, `features/feature_catalog`

**Files:**
- Create: `core/mollar_catalog_domain/lib/src/value_objects/category_name.dart`
- Create: `core/mollar_catalog_domain/lib/src/value_objects/complement_name.dart`
- Modify: `core/mollar_catalog_domain/lib/src/entities/category.dart` — `String name` → `CategoryName name`
- Modify: `core/mollar_catalog_domain/lib/src/entities/complement.dart` — `String name` → `ComplementName name`, `double price` → `Money price`
- Modify: `core/mollar_catalog_domain/lib/mollar_catalog_domain.dart` — export new VOs
- Modify: `features/feature_catalog/lib/src/domain/usecases/create_category_use_case.dart` — remove inline enum, use VO
- Modify: `features/feature_catalog/lib/src/domain/usecases/update_category_use_case.dart` — remove inline enum, use VO
- Modify: `features/feature_catalog/lib/src/domain/usecases/create_complement_use_case.dart` — remove inline enums, use VOs
- Modify: `features/feature_catalog/lib/src/domain/usecases/update_complement_use_case.dart` — remove inline enums, use VOs
- Modify: `features/feature_catalog/lib/src/data/repositories/category_repository_impl.dart` — `_toDomain` uses `CategoryName.fromTrusted()`
- Modify: `features/feature_catalog/lib/src/data/repositories/complement_repository_impl.dart` — `_toDomain` uses `ComplementName.fromTrusted()`, `Money.fromTrusted()`
- Modify: `features/feature_catalog/lib/src/presentation/bloc/category_bloc.dart` — construct with VO
- Modify: `features/feature_catalog/lib/src/presentation/bloc/product_bloc.dart` — Complement refs if any
- Update all affected tests

**Pattern reference:** `core/mollar_catalog_domain/lib/src/value_objects/product_name.dart`

### Task 1B: InvoiceHash VO

**Packages:** `core/mollar_invoice_domain`

**Files:**
- Create: `core/mollar_invoice_domain/lib/src/value_objects/invoice_hash.dart`
- Modify: `core/mollar_invoice_domain/lib/src/entities/invoice.dart` — `String? currentHash/previousHash` → `InvoiceHash?`
- Modify: `core/mollar_invoice_domain/lib/src/services/invoice_hash_service.dart` — return `InvoiceHash`
- Modify: `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart` — export new VO
- Modify: `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart` — `_toDomain` uses `InvoiceHash.fromTrusted()`
- Update all affected tests

**Validation rules:** Non-empty, 64 hex characters (SHA-256 output), lowercase.

### Task 1C: CartItem Money Migration

**Packages:** `features/feature_pos`

**Files:**
- Modify: `features/feature_pos/lib/src/domain/entities/cart_item.dart` — `double? adHocPrice` → `Money?`, `double? priceOverride` → `Money?`, computed getters return `Money`
- Update all affected tests and consumers in feature_pos

**Pattern:** Use `Money` arithmetic operators (`+`, `-`, `>=`) and `Money.zero` for fold operations.

---

## Batch 2 — Sealed State → Single Data Class Migration (PARALLEL)

Three independent tasks touching different features' presentation layers. Run after Batch 1 merges.

### Task 2A: Catalog Sealed States

**Package:** `features/feature_catalog`

**Files:**
- Rewrite: `features/feature_catalog/lib/src/presentation/bloc/product_state.dart`
- Rewrite: `features/feature_catalog/lib/src/presentation/bloc/category_state.dart`
- Modify: `features/feature_catalog/lib/src/presentation/bloc/product_bloc.dart` — emit via `state.copyWith()`
- Modify: `features/feature_catalog/lib/src/presentation/bloc/category_bloc.dart` — emit via `state.copyWith()`
- Modify: all widget consumers (switch → if/getter pattern)
- Update all BLoC tests

**Target pattern:** Single `Equatable` data class + `Status` enum (see DDD_RULES.md §10 Rule 1).

### Task 2B: Invoice Sealed States

**Package:** `features/feature_invoice`

**Files:**
- Rewrite: `features/feature_invoice/lib/src/presentation/bloc/invoice_list_state.dart`
- Rewrite: `features/feature_invoice/lib/src/presentation/bloc/invoice_detail_state.dart`
- Rewrite: `features/feature_invoice/lib/src/presentation/bloc/rectificativa_state.dart`
- Rewrite: `features/feature_invoice/lib/src/presentation/bloc/sync_status_state.dart`
- Modify: corresponding BLoCs — emit via `state.copyWith()`
- Modify: all widget consumers
- Update all BLoC tests

### Task 2C: Settings Sealed State

**Package:** `features/feature_settings`

**Files:**
- Rewrite: `features/feature_settings/lib/src/presentation/bloc/business_settings_state.dart`
- Modify: `features/feature_settings/lib/src/presentation/bloc/business_settings_bloc.dart` — emit via `state.copyWith()`
- Modify: `features/feature_settings/lib/src/presentation/pages/business_settings_page.dart` — switch → getter pattern
- Update all BLoC tests

---

## Execution Order

```
Batch 1 (parallel worktrees):
  ├── 1A: Catalog VOs          ─┐
  ├── 1B: InvoiceHash VO       ─┼── merge sequentially into main
  └── 1C: CartItem Money        ─┘

Batch 2 (parallel worktrees, after Batch 1):
  ├── 2A: Catalog sealed→data  ─┐
  ├── 2B: Invoice sealed→data  ─┼── merge sequentially into main
  └── 2C: Settings sealed→data ─┘

Final: melos run test (full suite)
```
