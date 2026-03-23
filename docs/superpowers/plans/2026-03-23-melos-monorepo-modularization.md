# Melos Monorepo Modularization Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Restructure the Mollar TPV single-package Flutter app into a Melos monorepo with 12 packages enforcing Clean Architecture boundaries at compile time.

**Architecture:** Shared domain packages hold entities + repository interfaces. Feature packages implement those interfaces and expose DI, routes, and Drift tables through barrel files. The `app` shell assembles everything (database, router, DI). Features never import each other.

**Tech Stack:** Flutter 3.11+, Melos 7, Drift, flutter_bloc, go_router, fpdart, freezed, get_it

**Spec:** [2026-03-23-melos-monorepo-modularization-design.md](../specs/2026-03-23-melos-monorepo-modularization-design.md)

## General Notes

- **Generated files (`.freezed.dart`, `.g.dart`):** Do NOT move generated files. Delete them from the old location and regenerate via `build_runner` in the new package. This avoids stale imports in generated code.
- **Each task's `dart pub get`:** Until all packages exist, run `dart pub get` only inside individual packages (not at workspace root). Task 1 creates skeleton pubspecs for all packages first to avoid workspace resolution failures.

---

## Design Decision: Cross-Feature Dependency Resolution

The current code has 3 cross-feature imports that violate the "features never import features" rule. Here's how we resolve each:

### 1. feature_pos → feature_invoice (CartBloc uses IssueInvoiceUseCase, Invoice, InvoiceLineItem)

**Solution:** Create `mollar_invoice_domain` in `core/`. Move `Invoice`, `InvoiceLineItem`, `InvoiceRepository` (interface), and all invoice use cases there. Both `feature_pos` and `feature_invoice` depend on `mollar_invoice_domain`.

### 2. feature_pos → feature_catalog (PosPage uses CategoryBloc, ProductBloc, their states/events)

**Problem:** `PosPage` directly imports and uses `CategoryBloc`, `CategoryState`, `ProductBloc`, `ProductState`, `ProductEvent` from `feature_catalog`. This is a deep presentation-layer coupling — PosPage pattern-matches on `CategoryState.loaded` etc.

**Solution (KISS — tech debt):** `feature_pos` declares `feature_catalog` as an explicit package dependency. This is documented as tech debt. The POS route builder moves from `feature_pos/routes/` to `app/router/` (since app is where BlocProviders are wired), but `PosPage` itself still imports catalog bloc types via `package:feature_catalog/feature_catalog.dart`.

To fully decouple later: create abstract catalog state interfaces in `mollar_catalog_domain` and have POS depend only on those.

```dart
// Future clean solution (NOT implemented now):
// mollar_catalog_domain/src/presentation/catalog_provider.dart
abstract class CatalogProvider {
  Stream<List<Category>> watchCategories();
  Stream<List<Product>> watchProducts({String? categoryId});
}
```

No — this over-engineers it. The BLoC types are the problem.

**PRAGMATIC FINAL ANSWER:** Since `feature_pos` is deeply coupled to `feature_catalog`'s presentation (it uses CategoryBloc, ProductBloc, their states and events), we accept this coupling temporarily by having `feature_pos` depend on `feature_catalog` as a declared package dependency. This is documented as tech debt to resolve later by extracting a shared catalog presentation API. This is KISS — we're not redesigning the presentation layer during a migration.

### 3. feature_settings → feature_client (SettingsRoutes wires ClientListPage)

**Solution:** Move the client sub-route from `SettingsRoutes` into `app/router/`. The app shell wires `ClientBloc` and `ClientListPage` as a child route of `/settings`. `feature_settings` no longer imports `feature_client`. The `feature_client` package exports its `ClientBloc`, `ClientEvent`, and `ClientListPage` through its barrel file for the app to use.

---

## Updated Dependency Graph

```
app ──→ all features, all core

feature_catalog   ──→ mollar_core, mollar_catalog_domain, mollar_design_system
feature_client    ──→ mollar_core, mollar_client_domain, mollar_design_system
feature_invoice   ──→ mollar_core, mollar_invoice_domain, mollar_catalog_domain, mollar_client_domain, mollar_design_system
feature_pos       ──→ mollar_core, mollar_catalog_domain, mollar_client_domain, mollar_invoice_domain, mollar_design_system, feature_catalog (TECH DEBT)
feature_settings  ──→ mollar_core, mollar_business_domain, mollar_design_system

mollar_catalog_domain  ──→ mollar_core
mollar_client_domain   ──→ mollar_core
mollar_business_domain ──→ mollar_core
mollar_invoice_domain  ──→ mollar_core
mollar_design_system   ──→ (flutter SDK only)
```

---

## File Map

### New files to CREATE:

**Root:**
- `melos.yaml`
- `pubspec.yaml` (workspace root — replaces current app pubspec)

**core/mollar_core/:**
- `pubspec.yaml`
- `lib/mollar_core.dart` (barrel)
- `lib/src/failures/failure.dart` (moved from core/core_domain/failures/)
- `lib/src/enums/iva_type.dart` (moved)
- `lib/src/value_objects/spanish_tax_id.dart` (moved)
- `lib/src/usecases/use_case.dart` (moved)
- `test/` (moved matching tests)

**core/mollar_catalog_domain/:**
- `pubspec.yaml`
- `lib/mollar_catalog_domain.dart` (barrel)
- `lib/src/entities/product.dart` (moved from core/core_domain/entities/)
- `lib/src/entities/category.dart` (moved)
- `lib/src/repositories/product_repository.dart` (moved from core/core_domain/repositories/)
- `lib/src/repositories/category_repository.dart` (moved)
- `test/` (moved matching tests)

**core/mollar_client_domain/:**
- `pubspec.yaml`
- `lib/mollar_client_domain.dart` (barrel)
- `lib/src/entities/client.dart` (moved)
- `lib/src/repositories/client_repository.dart` (moved)
- `test/` (moved matching tests)

**core/mollar_business_domain/:**
- `pubspec.yaml`
- `lib/mollar_business_domain.dart` (barrel)
- `lib/src/entities/business_config.dart` (moved)
- `lib/src/repositories/business_config_repository.dart` (moved)
- `test/` (moved matching tests)

**core/mollar_invoice_domain/:**
- `pubspec.yaml`
- `lib/mollar_invoice_domain.dart` (barrel)
- `lib/src/entities/invoice.dart` (moved from feature_invoice/domain/entities/)
- `lib/src/repositories/invoice_repository.dart` (moved from feature_invoice/domain/repositories/)
- `lib/src/usecases/issue_invoice_use_case.dart` (moved)
- `lib/src/usecases/get_invoice_use_case.dart` (moved)
- `lib/src/usecases/get_invoices_use_case.dart` (moved)
- `lib/src/usecases/void_invoice_use_case.dart` (moved)
- `lib/src/usecases/export_invoice_use_case.dart` (moved)

**core/mollar_design_system/:**
- `pubspec.yaml`
- `lib/mollar_design_system.dart` (barrel — rename of design_system.dart)
- `lib/src/atoms/` (moved from core/design_system/atoms/)
- `lib/src/molecules/` (moved)
- `lib/src/organisms/` (moved)
- `lib/src/theme/` (moved)
- `lib/src/previews/` (moved)
- `test/` (moved matching tests)

**features/feature_catalog/:**
- `pubspec.yaml`
- `lib/feature_catalog.dart` (barrel)
- `lib/src/` (moved from features/feature_catalog/ — all data, domain/usecases, presentation, di, routes)
- `test/` (moved)

**features/feature_client/:**
- `pubspec.yaml`
- `lib/feature_client.dart` (barrel — exports DI, routes, tables, AND ClientBloc/ClientEvent/ClientListPage for app wiring)
- `lib/src/` (moved)
- `test/` (moved)

**features/feature_invoice/:**
- `pubspec.yaml`
- `lib/feature_invoice.dart` (barrel)
- `lib/src/` (moved — NOTE: domain/entities and domain/repositories and domain/usecases have moved to mollar_invoice_domain)
- `test/` (moved)

**features/feature_pos/:**
- `pubspec.yaml`
- `lib/feature_pos.dart` (barrel — exports DI, PosPage, CartBloc types)
- `lib/src/` (moved — NOTE: routes file removed, route wiring moves to app/)
- `test/` (moved)

**features/feature_settings/:**
- `pubspec.yaml`
- `lib/feature_settings.dart` (barrel — exports DI, routes, tables)
- `lib/src/` (moved — NOTE: client sub-route removed from settings_routes.dart)
- `test/` (moved)

**app/:**
- `pubspec.yaml`
- `lib/main.dart` (moved)
- `lib/src/app.dart` (moved)
- `lib/src/di/injection.dart` (moved, updated imports)
- `lib/src/router/app_router.dart` (moved, updated — now owns POS route and client sub-route)
- `lib/src/router/onboarding_guard.dart` (moved)
- `lib/src/database/app_database.dart` (moved from core/core_data/database/)
- `lib/src/scaffold/` (moved)
- `test/` (moved)

**libraries/mollar_network/ (skeleton only):**
- `pubspec.yaml`
- `lib/mollar_network.dart` (empty barrel)
- `lib/src/.gitkeep`

### Files to DELETE after migration:
- Old `lib/` directory at root
- Old `test/` directory at root
- Old root `pubspec.yaml` (replaced by workspace root)
- `analysis_options.yaml` at root (each package gets its own or inherits)

---

## Tasks

### Task 1: Create workspace root, melos.yaml, and all package skeletons

**Files:**
- Modify: `pubspec.yaml` (rewrite as workspace root)
- Create: `melos.yaml`
- Create: skeleton `pubspec.yaml` for all 12 packages (so workspace resolution works from the start)

- [ ] **Step 1: Back up current pubspec.yaml**

```bash
cp pubspec.yaml pubspec.yaml.bak
```

- [ ] **Step 1b: Create all package directory skeletons with minimal pubspec.yaml files**

Create the directory structure and minimal pubspec.yaml for every package. This ensures the workspace declaration can resolve immediately. Each subsequent task will flesh out the actual pubspec with correct dependencies.

```bash
# Core packages
mkdir -p core/{mollar_core,mollar_catalog_domain,mollar_client_domain,mollar_business_domain,mollar_invoice_domain,mollar_design_system}/lib
# Feature packages
mkdir -p features/{feature_catalog,feature_client,feature_invoice,feature_pos,feature_settings}/lib
# Library packages
mkdir -p libraries/mollar_network/lib
# App package
mkdir -p app/lib
```

For each directory, create a minimal `pubspec.yaml`:

```yaml
# Example: core/mollar_core/pubspec.yaml (repeat for all 12)
name: <package_name>
publish_to: 'none'
version: 0.0.1
environment:
  sdk: ^3.11.0
resolution: workspace
```

- [ ] **Step 2: Rewrite root pubspec.yaml as workspace root**

```yaml
name: mollar_tpv_workspace
publish_to: 'none'

environment:
  sdk: ^3.11.0

workspace:
  - app
  - core/*
  - features/*
  - libraries/*

dev_dependencies:
  melos: ^7.0.0
```

- [ ] **Step 3: Create melos.yaml**

```yaml
name: mollar_tpv

packages:
  - app
  - core/**
  - features/**
  - libraries/**

scripts:
  analyze:
    description: Run static analysis across all packages
    run: melos exec -- flutter analyze
  format:
    description: Format all Dart code
    run: melos exec -- dart format .
  format_check:
    description: Check formatting (CI-friendly)
    run: melos exec -- dart format --set-exit-if-changed .
  test:
    description: Run all tests
    run: melos exec -- flutter test --concurrency=4
  generate:
    description: Run build_runner in packages that need it
    run: melos exec --depends-on=build_runner -- dart run build_runner build --delete-conflicting-outputs
  clean:
    description: Deep clean all packages
    run: melos exec -- flutter clean
  prepare:
    description: Full workspace setup from scratch
    steps:
      - melos clean
      - melos bootstrap
      - melos run generate
      - melos run analyze
      - melos run test
```

- [ ] **Step 4: Commit**

```bash
git add pubspec.yaml melos.yaml
git commit -m "chore: set up Melos workspace root and melos.yaml"
```

---

### Task 2: Create mollar_core package

**Files:**
- Create: `core/mollar_core/pubspec.yaml`
- Create: `core/mollar_core/lib/mollar_core.dart`
- Move: `lib/core/core_domain/failures/failure.dart` → `core/mollar_core/lib/src/failures/failure.dart`
- Move: `lib/core/core_domain/enums/iva_type.dart` → `core/mollar_core/lib/src/enums/iva_type.dart`
- Move: `lib/core/core_domain/value_objects/spanish_tax_id.dart` → `core/mollar_core/lib/src/value_objects/spanish_tax_id.dart`
- Move: `lib/core/core_domain/usecases/use_case.dart` → `core/mollar_core/lib/src/usecases/use_case.dart`
- Move: matching tests to `core/mollar_core/test/`

- [ ] **Step 1: Create directory structure**

```bash
mkdir -p core/mollar_core/lib/src/{failures,enums,value_objects,usecases}
mkdir -p core/mollar_core/test/{enums,value_objects}
```

- [ ] **Step 2: Create pubspec.yaml**

```yaml
name: mollar_core
description: Cross-cutting domain types for Mollar TPV
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  fpdart: ^1.1.0
  freezed_annotation: ^3.0.0

dev_dependencies:
  build_runner: any
  freezed: any
  flutter_test:
    sdk: flutter
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 3: Move source files**

Move each file, updating the `package:mollar_tpv/core/core_domain/...` imports to `package:mollar_core/src/...`:

- `failure.dart` — no internal imports, just copy
- `iva_type.dart` — no internal imports, just copy
- `spanish_tax_id.dart` — imports `fpdart`, no internal imports
- `use_case.dart` — imports `fpdart`, `failure.dart`; update to `package:mollar_core/src/failures/failure.dart`

- [ ] **Step 4: Create barrel export**

```dart
// core/mollar_core/lib/mollar_core.dart
library mollar_core;

export 'src/enums/iva_type.dart';
export 'src/failures/failure.dart';
export 'src/usecases/use_case.dart';
export 'src/value_objects/spanish_tax_id.dart';
```

- [ ] **Step 5: Move tests**

- `test/core/core_domain/enums/iva_type_test.dart` → `core/mollar_core/test/enums/iva_type_test.dart`
- `test/core/core_domain/value_objects/spanish_tax_id_test.dart` → `core/mollar_core/test/value_objects/spanish_tax_id_test.dart`

Update imports in tests to use `package:mollar_core/mollar_core.dart`.

- [ ] **Step 6: Verify package resolves**

```bash
cd core/mollar_core && dart pub get && cd ../..
```

- [ ] **Step 7: Run tests**

```bash
cd core/mollar_core && flutter test && cd ../..
```

- [ ] **Step 8: Commit**

```bash
git add core/mollar_core/
git commit -m "feat: extract mollar_core package (failures, enums, value objects, use case base)"
```

---

### Task 3: Create mollar_catalog_domain package

**Files:**
- Create: `core/mollar_catalog_domain/pubspec.yaml`
- Create: `core/mollar_catalog_domain/lib/mollar_catalog_domain.dart`
- Move: `lib/core/core_domain/entities/product.dart` → `core/mollar_catalog_domain/lib/src/entities/product.dart`
- Move: `lib/core/core_domain/entities/category.dart` → `core/mollar_catalog_domain/lib/src/entities/category.dart`
- Move: `lib/core/core_domain/repositories/product_repository.dart` → `core/mollar_catalog_domain/lib/src/repositories/product_repository.dart`
- Move: `lib/core/core_domain/repositories/category_repository.dart` → `core/mollar_catalog_domain/lib/src/repositories/category_repository.dart`
- Move: matching tests

- [ ] **Step 1: Create directory structure**

```bash
mkdir -p core/mollar_catalog_domain/lib/src/{entities,repositories}
mkdir -p core/mollar_catalog_domain/test/entities
```

- [ ] **Step 2: Create pubspec.yaml**

```yaml
name: mollar_catalog_domain
description: Shared domain contracts for catalog data (Product, Category)
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  mollar_core:
    path: ../mollar_core
  fpdart: ^1.1.0
  freezed_annotation: ^3.0.0

dev_dependencies:
  build_runner: any
  freezed: any
  flutter_test:
    sdk: flutter
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 3: Move source files and update imports**

For each file, replace `package:mollar_tpv/core/core_domain/...` with appropriate `package:mollar_core/...` or `package:mollar_catalog_domain/src/...`.

Key import changes:
- `product.dart`: `import 'package:mollar_core/mollar_core.dart'` for `IvaType`
- `category.dart`: no core imports needed (pure freezed)
- `product_repository.dart`: `import 'package:mollar_core/mollar_core.dart'` for `Failure`, `import 'package:mollar_catalog_domain/src/entities/product.dart'`
- `category_repository.dart`: same pattern

- [ ] **Step 4: Create barrel export**

```dart
// core/mollar_catalog_domain/lib/mollar_catalog_domain.dart
library mollar_catalog_domain;

export 'src/entities/category.dart';
export 'src/entities/product.dart';
export 'src/repositories/category_repository.dart';
export 'src/repositories/product_repository.dart';
```

- [ ] **Step 5: Move tests and update imports**

- `test/core/core_domain/entities/product_test.dart` → `core/mollar_catalog_domain/test/entities/product_test.dart`
- `test/core/core_domain/entities/category_test.dart` → `core/mollar_catalog_domain/test/entities/category_test.dart`

- [ ] **Step 6: Run build_runner for freezed**

```bash
cd core/mollar_catalog_domain && dart pub get && dart run build_runner build --delete-conflicting-outputs && cd ../..
```

- [ ] **Step 7: Run tests**

```bash
cd core/mollar_catalog_domain && flutter test && cd ../..
```

- [ ] **Step 8: Commit**

```bash
git add core/mollar_catalog_domain/
git commit -m "feat: extract mollar_catalog_domain package (Product, Category entities + repository interfaces)"
```

---

### Task 4: Create mollar_client_domain package

**Files:**
- Create: `core/mollar_client_domain/pubspec.yaml`
- Create: `core/mollar_client_domain/lib/mollar_client_domain.dart`
- Move: `lib/core/core_domain/entities/client.dart` → `core/mollar_client_domain/lib/src/entities/client.dart`
- Move: `lib/core/core_domain/repositories/client_repository.dart` → `core/mollar_client_domain/lib/src/repositories/client_repository.dart`
- Move: `test/core/core_domain/entities/client_test.dart`

- [ ] **Step 1: Create directory structure**

```bash
mkdir -p core/mollar_client_domain/lib/src/{entities,repositories}
mkdir -p core/mollar_client_domain/test/entities
```

- [ ] **Step 2: Create pubspec.yaml**

```yaml
name: mollar_client_domain
description: Shared domain contracts for client data
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  mollar_core:
    path: ../mollar_core
  fpdart: ^1.1.0
  freezed_annotation: ^3.0.0

dev_dependencies:
  build_runner: any
  freezed: any
  flutter_test:
    sdk: flutter
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 3: Move source files and update imports**

- `client.dart`: update `SpanishTaxId` import to `package:mollar_core/mollar_core.dart`
- `client_repository.dart`: update `Failure` and `Client` imports

- [ ] **Step 4: Create barrel export**

```dart
library mollar_client_domain;

export 'src/entities/client.dart';
export 'src/repositories/client_repository.dart';
```

- [ ] **Step 5: Move tests, run build_runner, run tests**

```bash
cd core/mollar_client_domain && dart pub get && dart run build_runner build --delete-conflicting-outputs && flutter test && cd ../..
```

- [ ] **Step 6: Commit**

```bash
git add core/mollar_client_domain/
git commit -m "feat: extract mollar_client_domain package (Client entity + repository interface)"
```

---

### Task 5: Create mollar_business_domain package

**Files:**
- Create: `core/mollar_business_domain/pubspec.yaml`
- Create: `core/mollar_business_domain/lib/mollar_business_domain.dart`
- Move: `lib/core/core_domain/entities/business_config.dart` → `core/mollar_business_domain/lib/src/entities/business_config.dart`
- Move: `lib/core/core_domain/repositories/business_config_repository.dart` → `core/mollar_business_domain/lib/src/repositories/business_config_repository.dart`
- Move: `test/core/core_domain/entities/business_config_test.dart`

- [ ] **Step 1: Create directory structure**

```bash
mkdir -p core/mollar_business_domain/lib/src/{entities,repositories}
mkdir -p core/mollar_business_domain/test/entities
```

- [ ] **Step 2: Create pubspec.yaml**

```yaml
name: mollar_business_domain
description: Shared domain contracts for business configuration
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  mollar_core:
    path: ../mollar_core
  fpdart: ^1.1.0
  freezed_annotation: ^3.0.0

dev_dependencies:
  build_runner: any
  freezed: any
  flutter_test:
    sdk: flutter
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 3: Move source files and update imports**

- `business_config.dart`: update `IvaType` import to `package:mollar_core/mollar_core.dart`
- `business_config_repository.dart`: update `Failure` and `BusinessConfig` imports

- [ ] **Step 4: Create barrel, run build_runner, run tests**

```dart
library mollar_business_domain;

export 'src/entities/business_config.dart';
export 'src/repositories/business_config_repository.dart';
```

- [ ] **Step 5: Commit**

```bash
git add core/mollar_business_domain/
git commit -m "feat: extract mollar_business_domain package (BusinessConfig entity + repository interface)"
```

---

### Task 6: Create mollar_invoice_domain package

**Files:**
- Create: `core/mollar_invoice_domain/pubspec.yaml`
- Create: `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`
- Move: `lib/features/feature_invoice/domain/entities/invoice.dart` → `core/mollar_invoice_domain/lib/src/entities/invoice.dart`
- Move: `lib/features/feature_invoice/domain/repositories/invoice_repository.dart` → `core/mollar_invoice_domain/lib/src/repositories/invoice_repository.dart`
- Move: all 5 use cases from `lib/features/feature_invoice/domain/usecases/` → `core/mollar_invoice_domain/lib/src/usecases/`

- [ ] **Step 1: Create directory structure**

```bash
mkdir -p core/mollar_invoice_domain/lib/src/{entities,repositories,usecases}
mkdir -p core/mollar_invoice_domain/test/
```

- [ ] **Step 2: Create pubspec.yaml**

```yaml
name: mollar_invoice_domain
description: Shared domain contracts for invoice data
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  mollar_core:
    path: ../mollar_core
  fpdart: ^1.1.0
  freezed_annotation: ^3.0.0

dev_dependencies:
  build_runner: any
  freezed: any
  flutter_test:
    sdk: flutter
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 3: Move source files and update imports**

- `invoice.dart`: update `IvaType` import to `package:mollar_core/mollar_core.dart`
- `invoice_repository.dart`: update `Failure` import to `package:mollar_core/mollar_core.dart`, `Invoice` to `package:mollar_invoice_domain/src/entities/invoice.dart`
- All 5 use cases: update imports to use `package:mollar_core/...` and `package:mollar_invoice_domain/src/...`

- [ ] **Step 4: Create barrel export**

```dart
library mollar_invoice_domain;

export 'src/entities/invoice.dart';
export 'src/repositories/invoice_repository.dart';
export 'src/usecases/export_invoice_use_case.dart';
export 'src/usecases/get_invoice_use_case.dart';
export 'src/usecases/get_invoices_use_case.dart';
export 'src/usecases/issue_invoice_use_case.dart';
export 'src/usecases/void_invoice_use_case.dart';
```

- [ ] **Step 5: Run build_runner and tests**

```bash
cd core/mollar_invoice_domain && dart pub get && dart run build_runner build --delete-conflicting-outputs && flutter test && cd ../..
```

- [ ] **Step 6: Commit**

```bash
git add core/mollar_invoice_domain/
git commit -m "feat: extract mollar_invoice_domain package (Invoice entity, repository interface, use cases)"
```

---

### Task 7: Create mollar_design_system package

**Files:**
- Create: `core/mollar_design_system/pubspec.yaml`
- Create: `core/mollar_design_system/lib/mollar_design_system.dart`
- Move: entire `lib/core/design_system/` → `core/mollar_design_system/lib/src/`
- Move: `test/core/design_system/` → `core/mollar_design_system/test/`

- [ ] **Step 1: Create directory structure**

```bash
mkdir -p core/mollar_design_system/lib/src
mkdir -p core/mollar_design_system/test
```

- [ ] **Step 2: Create pubspec.yaml**

```yaml
name: mollar_design_system
description: Mollar UI kit - atoms, molecules, organisms, theme
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  flutter:
    sdk: flutter
  google_fonts: ^8.0.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 3: Move SideRailItem data class into design system**

`mollar_side_rail.dart` currently imports `SideRailItem` from `app/scaffold/navigation_config.dart`. This creates a design_system → app dependency that would break in a separate package.

Fix: Move the `SideRailItem` class into `core/mollar_design_system/lib/src/organisms/side_rail_item.dart`. Keep the `navigationItems` constant list in `app/scaffold/navigation_config.dart` (it references route names which are app-specific).

```dart
// core/mollar_design_system/lib/src/organisms/side_rail_item.dart
import 'package:flutter/material.dart';

class SideRailItem {
  const SideRailItem({
    required this.label,
    required this.icon,
    required this.routeName,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String routeName;
  final String route;
}
```

Update `mollar_side_rail.dart` to import `SideRailItem` from the local path instead of from `app/`.

- [ ] **Step 4: Move all other source files**

Move the entire directory tree. Update internal imports from `package:mollar_tpv/core/design_system/...` to `package:mollar_design_system/src/...`.

The current `design_system.dart` barrel becomes `mollar_design_system.dart`. Export `SideRailItem` from the barrel.

- [ ] **Step 5: Move tests and update imports**

Move `test/core/design_system/` → `core/mollar_design_system/test/`

- [ ] **Step 6: Run tests**

```bash
cd core/mollar_design_system && dart pub get && flutter test && cd ../..
```

- [ ] **Step 7: Commit**

```bash
git add core/mollar_design_system/
git commit -m "feat: extract mollar_design_system package (atoms, molecules, organisms, theme)"
```

---

### Task 8: Create feature_catalog package

**Files:**
- Create: `features/feature_catalog/pubspec.yaml`
- Create: `features/feature_catalog/lib/feature_catalog.dart` (barrel)
- Move: `lib/features/feature_catalog/` → `features/feature_catalog/lib/src/`
- Move: `lib/core/core_data/services/image_service.dart` → `features/feature_catalog/lib/src/data/services/image_service.dart`
- Move: `test/features/feature_catalog/` → `features/feature_catalog/test/`

- [ ] **Step 1: Create directory structure**

```bash
mkdir -p features/feature_catalog/lib/src
mkdir -p features/feature_catalog/test
```

- [ ] **Step 2: Create pubspec.yaml**

```yaml
name: feature_catalog
description: Catalog management feature (products, categories)
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  flutter:
    sdk: flutter
  mollar_core:
    path: ../../core/mollar_core
  mollar_catalog_domain:
    path: ../../core/mollar_catalog_domain
  mollar_design_system:
    path: ../../core/mollar_design_system
  drift: ^2.16.0
  flutter_bloc: ^9.1.0
  fpdart: ^1.1.0
  get_it: ^8.0.3
  go_router: ^17.1.0
  image_picker: ^1.2.1

dev_dependencies:
  build_runner: any
  drift_dev: ^2.16.0
  flutter_test:
    sdk: flutter
  bloc_test: any
  mocktail: any
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 3: Move source files**

Move entire `lib/features/feature_catalog/{data,di,domain,presentation,routes}` tree into `features/feature_catalog/lib/src/`.

Move `ImageService` from core to `features/feature_catalog/lib/src/data/services/`.
Move `test/core/core_data/services/image_service_test.dart` → `features/feature_catalog/test/data/services/image_service_test.dart`.

Update ALL imports:
- `package:mollar_tpv/core/core_domain/...` → `package:mollar_core/mollar_core.dart` or `package:mollar_catalog_domain/mollar_catalog_domain.dart`
- `package:mollar_tpv/core/core_data/...` → local paths within the package
- `package:mollar_tpv/features/feature_catalog/...` → `package:feature_catalog/src/...`
- `package:mollar_tpv/core/design_system/...` → `package:mollar_design_system/mollar_design_system.dart`

- [ ] **Step 4: Create barrel export**

```dart
library feature_catalog;

export 'src/di/catalog_injection.dart';
export 'src/routes/catalog_routes.dart';
export 'src/data/tables/catalog_tables.dart';
// Export blocs for app-level route wiring and for feature_pos (tech debt)
export 'src/presentation/bloc/category_bloc.dart';
export 'src/presentation/bloc/category_event.dart';
export 'src/presentation/bloc/category_state.dart';
export 'src/presentation/bloc/product_bloc.dart';
export 'src/presentation/bloc/product_event.dart';
export 'src/presentation/bloc/product_state.dart';
```

- [ ] **Step 5: Move tests, run build_runner, run tests**

- [ ] **Step 6: Commit**

```bash
git add features/feature_catalog/
git commit -m "feat: extract feature_catalog package"
```

---

### Task 9: Create feature_client package

**Files:**
- Create: `features/feature_client/pubspec.yaml`
- Create: `features/feature_client/lib/feature_client.dart` (barrel)
- Move: `lib/features/feature_client/` → `features/feature_client/lib/src/`
- Copy: `lib/core/core_data/converters/spanish_tax_id_converter.dart` → `features/feature_client/lib/src/data/converters/spanish_tax_id_converter.dart`
- NOTE: `feature_settings` also uses `SpanishTaxIdConverter` — it gets its own copy in Task 12
- Move: `test/core/core_data/converters/spanish_tax_id_converter_test.dart` → `features/feature_client/test/data/converters/spanish_tax_id_converter_test.dart`
- Move: `test/features/feature_client/` → `features/feature_client/test/`

- [ ] **Step 1: Create directory structure and pubspec.yaml**

```yaml
name: feature_client
description: Client management feature
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  flutter:
    sdk: flutter
  mollar_core:
    path: ../../core/mollar_core
  mollar_client_domain:
    path: ../../core/mollar_client_domain
  mollar_design_system:
    path: ../../core/mollar_design_system
  drift: ^2.16.0
  flutter_bloc: ^9.1.0
  fpdart: ^1.1.0
  get_it: ^8.0.3
  go_router: ^17.1.0

dev_dependencies:
  build_runner: any
  drift_dev: ^2.16.0
  flutter_test:
    sdk: flutter
  bloc_test: any
  mocktail: any
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 2: Move source files and update imports**

Move `SpanishTaxIdConverter` here since client tables use it for the NIF column.

- [ ] **Step 3: Create barrel export**

```dart
library feature_client;

export 'src/di/client_injection.dart';
export 'src/data/tables/client_tables.dart';
// Exported for app-level route wiring (client sub-route under settings)
export 'src/presentation/bloc/client_bloc.dart';
export 'src/presentation/bloc/client_event.dart';
export 'src/presentation/pages/client_list_page.dart';
```

- [ ] **Step 4: Move tests, run build_runner, run tests**

- [ ] **Step 5: Commit**

```bash
git add features/feature_client/
git commit -m "feat: extract feature_client package"
```

---

### Task 10: Create feature_invoice package

**Files:**
- Create: `features/feature_invoice/pubspec.yaml`
- Create: `features/feature_invoice/lib/feature_invoice.dart` (barrel)
- Move: `lib/features/feature_invoice/{data,di,presentation,routes}` → `features/feature_invoice/lib/src/`
- NOTE: domain/ has already moved to mollar_invoice_domain in Task 6
- Move: `test/features/feature_invoice/` → `features/feature_invoice/test/`

- [ ] **Step 1: Create directory structure and pubspec.yaml**

```yaml
name: feature_invoice
description: Invoice management feature
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  flutter:
    sdk: flutter
  mollar_core:
    path: ../../core/mollar_core
  mollar_invoice_domain:
    path: ../../core/mollar_invoice_domain
  mollar_catalog_domain:
    path: ../../core/mollar_catalog_domain
  mollar_client_domain:
    path: ../../core/mollar_client_domain
  mollar_design_system:
    path: ../../core/mollar_design_system
  drift: ^2.16.0
  flutter_bloc: ^9.1.0
  fpdart: ^1.1.0
  get_it: ^8.0.3
  go_router: ^17.1.0
  uuid: ^4.5.1

dev_dependencies:
  build_runner: any
  drift_dev: ^2.16.0
  flutter_test:
    sdk: flutter
  bloc_test: any
  mocktail: any
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 2: Move source files and update imports**

All `feature_invoice/domain/...` imports change to `package:mollar_invoice_domain/mollar_invoice_domain.dart`.

- [ ] **Step 3: Create barrel export**

```dart
library feature_invoice;

export 'src/di/invoice_injection.dart';
export 'src/routes/invoice_routes.dart';
export 'src/data/tables/invoice_tables.dart';
```

- [ ] **Step 4: Move tests, run build_runner, run tests**

- [ ] **Step 5: Commit**

```bash
git add features/feature_invoice/
git commit -m "feat: extract feature_invoice package"
```

---

### Task 11: Create feature_pos package

**Files:**
- Create: `features/feature_pos/pubspec.yaml`
- Create: `features/feature_pos/lib/feature_pos.dart` (barrel)
- Move: `lib/features/feature_pos/{di,domain,presentation}` → `features/feature_pos/lib/src/`
- NOTE: `routes/pos_routes.dart` moves to `app/` (route wiring needs catalog blocs)
- Move: `test/features/feature_pos/` → `features/feature_pos/test/`

- [ ] **Step 1: Create directory structure and pubspec.yaml**

```yaml
name: feature_pos
description: Point of Sale main screen feature
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  flutter:
    sdk: flutter
  mollar_core:
    path: ../../core/mollar_core
  mollar_catalog_domain:
    path: ../../core/mollar_catalog_domain
  mollar_client_domain:
    path: ../../core/mollar_client_domain
  mollar_invoice_domain:
    path: ../../core/mollar_invoice_domain
  mollar_design_system:
    path: ../../core/mollar_design_system
  feature_catalog:
    path: ../feature_catalog
  flutter_bloc: ^9.1.0
  fpdart: ^1.1.0
  freezed_annotation: ^3.0.0
  get_it: ^8.0.3

dev_dependencies:
  build_runner: any
  freezed: any
  flutter_test:
    sdk: flutter
  bloc_test: any
  mocktail: any
  very_good_analysis: any

resolution: workspace
```

Note: `feature_catalog` dependency is tech debt — `PosPage` uses `CategoryBloc`, `ProductBloc` types directly.

- [ ] **Step 2: Move source files and update imports**

- `cart_bloc.dart`: update invoice imports to `package:mollar_invoice_domain/mollar_invoice_domain.dart`
- `pos_page.dart`: update catalog imports to `package:feature_catalog/feature_catalog.dart`
- `cart_item.dart`: update product import to `package:mollar_catalog_domain/mollar_catalog_domain.dart`
- Remove `routes/pos_routes.dart` from this package (moves to app)

- [ ] **Step 3: Create barrel export**

```dart
library feature_pos;

export 'src/di/pos_injection.dart';
export 'src/presentation/bloc/cart_bloc.dart';
export 'src/presentation/pages/pos_page.dart';
```

- [ ] **Step 4: Move tests, run build_runner, run tests**

- [ ] **Step 5: Commit**

```bash
git add features/feature_pos/
git commit -m "feat: extract feature_pos package (depends on feature_catalog as tech debt)"
```

---

### Task 12: Create feature_settings package

**Files:**
- Create: `features/feature_settings/pubspec.yaml`
- Create: `features/feature_settings/lib/feature_settings.dart` (barrel)
- Move: `lib/features/feature_settings/` → `features/feature_settings/lib/src/`
- Copy: `lib/core/core_data/converters/spanish_tax_id_converter.dart` → `features/feature_settings/lib/src/data/converters/spanish_tax_id_converter.dart` (duplicate — also used by feature_client)
- NOTE: Remove client sub-route from `settings_routes.dart` (moves to app)
- Move: `test/features/feature_settings/` → `features/feature_settings/test/`

- [ ] **Step 1: Create directory structure and pubspec.yaml**

```yaml
name: feature_settings
description: Business settings feature
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  flutter:
    sdk: flutter
  mollar_core:
    path: ../../core/mollar_core
  mollar_business_domain:
    path: ../../core/mollar_business_domain
  mollar_design_system:
    path: ../../core/mollar_design_system
  drift: ^2.16.0
  flutter_bloc: ^9.1.0
  fpdart: ^1.1.0
  get_it: ^8.0.3
  go_router: ^17.1.0

dev_dependencies:
  build_runner: any
  drift_dev: ^2.16.0
  flutter_test:
    sdk: flutter
  bloc_test: any
  mocktail: any
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 2: Move source files and update imports**

**Critical:** Remove the client sub-route from `settings_routes.dart`. The routes should only contain the `/settings` route with the `BusinessSettingsPage`. The client sub-route (`/settings/clients`) will be wired in `app/router/app_router.dart`.

Also remove the `OnboardingGuard` import from settings_routes — the app shell handles the listener.

- [ ] **Step 3: Create barrel export**

```dart
library feature_settings;

export 'src/di/settings_injection.dart';
export 'src/routes/settings_routes.dart';
export 'src/data/tables/business_config_tables.dart';
// Export for app-level onboarding guard listener
export 'src/presentation/bloc/business_settings_bloc.dart';
export 'src/presentation/bloc/business_settings_event.dart';
export 'src/presentation/bloc/business_settings_state.dart';
```

- [ ] **Step 4: Move tests, run build_runner, run tests**

- [ ] **Step 5: Commit**

```bash
git add features/feature_settings/
git commit -m "feat: extract feature_settings package (client sub-route moved to app)"
```

---

### Task 13: Create app shell package

**Files:**
- Create: `app/pubspec.yaml`
- Move: `lib/main.dart` → `app/lib/main.dart`
- Move: `lib/app/app.dart` → `app/lib/src/app.dart`
- Move: `lib/app/di/injection.dart` → `app/lib/src/di/injection.dart`
- Move: `lib/app/router/app_router.dart` → `app/lib/src/router/app_router.dart` (updated: owns POS route + client sub-route)
- Move: `lib/app/router/onboarding_guard.dart` → `app/lib/src/router/onboarding_guard.dart`
- Move: `lib/core/core_data/database/app_database.dart` → `app/lib/src/database/app_database.dart`
- Move: `lib/app/scaffold/` → `app/lib/src/scaffold/`
- Move: `test/app/` → `app/test/`

- [ ] **Step 1: Create directory structure**

```bash
mkdir -p app/lib/src/{di,router,database,scaffold}
mkdir -p app/test
```

- [ ] **Step 2: Create pubspec.yaml**

```yaml
name: mollar_tpv
description: "Mollar TPV - Point of Sale System"
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: ^3.11.0

dependencies:
  flutter:
    sdk: flutter
  # Core packages
  mollar_core:
    path: ../core/mollar_core
  mollar_catalog_domain:
    path: ../core/mollar_catalog_domain
  mollar_client_domain:
    path: ../core/mollar_client_domain
  mollar_business_domain:
    path: ../core/mollar_business_domain
  mollar_invoice_domain:
    path: ../core/mollar_invoice_domain
  mollar_design_system:
    path: ../core/mollar_design_system
  # Feature packages
  feature_catalog:
    path: ../features/feature_catalog
  feature_client:
    path: ../features/feature_client
  feature_invoice:
    path: ../features/feature_invoice
  feature_pos:
    path: ../features/feature_pos
  feature_settings:
    path: ../features/feature_settings
  # External
  drift: ^2.16.0
  flutter_bloc: ^9.1.0
  get_it: ^8.0.3
  go_router: ^17.1.0
  path: ^1.9.1
  path_provider: ^2.1.5
  provider: ^6.1.5+1
  sqlite3_flutter_libs: ^0.5.20

dev_dependencies:
  build_runner: any
  drift_dev: ^2.16.0
  flutter_test:
    sdk: flutter
  mocktail: any
  very_good_analysis: any

resolution: workspace

flutter:
  uses-material-design: true
```

- [ ] **Step 3: Move and update app_database.dart**

Move from `lib/core/core_data/database/` to `app/lib/src/database/`. Update imports:

```dart
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_client/feature_client.dart';
import 'package:feature_invoice/feature_invoice.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
```

- [ ] **Step 4: Move and update injection.dart**

Update imports to use package imports:

```dart
import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/src/database/app_database.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:feature_client/feature_client.dart';
import 'package:feature_invoice/feature_invoice.dart';
import 'package:feature_pos/feature_pos.dart';
import 'package:feature_settings/feature_settings.dart';
```

- [ ] **Step 5: Move and update app_router.dart**

This file now owns:
1. POS route (was in `feature_pos/routes/`) — wires `CategoryBloc`, `ProductBloc`, `CartBloc` providers
2. Client sub-route under `/settings` (was in `feature_settings/routes/`)
3. All other feature routes (delegated to feature route classes)

```dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';
import 'package:feature_catalog/feature_catalog.dart';   // CategoryBloc, ProductBloc
import 'package:feature_client/feature_client.dart';     // ClientBloc, ClientListPage
import 'package:feature_invoice/feature_invoice.dart';   // InvoiceRoutes
import 'package:feature_pos/feature_pos.dart';           // CartBloc, PosPage
import 'package:feature_settings/feature_settings.dart'; // SettingsRoutes, BusinessSettingsBloc, BusinessSettingsPage

abstract final class AppRouter {
  static late final GoRouter router;

  static void init(OnboardingGuard guard) {
    router = GoRouter(
      initialLocation: '/',
      refreshListenable: guard,
      redirect: (context, state) {
        final onSettings = state.matchedLocation == SettingsRoutes.basePath;
        if (!guard.isConfigured && !onSettings) {
          return SettingsRoutes.basePath;
        }
        return null;
      },
      routes: [
        // POS route (app owns the wiring)
        GoRoute(
          path: '/',
          name: 'pos',
          builder: (context, state) {
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => GetIt.instance<CategoryBloc>()
                    ..add(const CategoriesLoadRequested()),
                ),
                BlocProvider(
                  create: (_) => GetIt.instance<ProductBloc>()
                    ..add(const ProductsLoadRequested()),
                ),
                BlocProvider.value(
                  value: GetIt.instance<CartBloc>(),
                ),
              ],
              child: const PosPage(),
            );
          },
        ),
        // Invoice routes
        ...InvoiceRoutes.routes,
        // Catalog routes
        ...CatalogRoutes.routes,
        // Settings route (inline builder — client sub-route wired here by app)
        GoRoute(
          path: SettingsRoutes.basePath,
          name: SettingsRoutes.settingsName,
          builder: (context, state) {
            return BlocProvider(
              create: (_) => GetIt.instance<BusinessSettingsBloc>()
                ..add(const BusinessSettingsLoadRequested()),
              child: BlocListener<BusinessSettingsBloc, BusinessSettingsState>(
                listenWhen: (previous, current) =>
                    current is BusinessSettingsSaved,
                listener: (context, state) {
                  GetIt.instance<OnboardingGuard>().markConfigured();
                },
                child: const BusinessSettingsPage(),
              ),
            );
          },
          routes: [
            GoRoute(
              path: 'clients',
              name: 'settings-clients',
              builder: (context, state) {
                return BlocProvider(
                  create: (_) => GetIt.instance<ClientBloc>()
                    ..add(const ClientsLoadRequested()),
                  child: const ClientListPage(),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
```

Note: The settings builder is fully inlined in `app_router.dart` because the app owns the `OnboardingGuard` listener and the client sub-route. `SettingsRoutes` in the feature package becomes a simple constants class (`basePath`, `settingsName`) with no route builder.

- [ ] **Step 6: Move remaining app files**

- `main.dart`, `app.dart`, `onboarding_guard.dart`, `scaffold/` files
- Update all imports to use package names

- [ ] **Step 7: Move app tests and update imports**

- [ ] **Step 8: Copy platform directories (android, ios, web, etc.) into app/**

The Flutter platform directories (`android/`, `ios/`, `web/`, `linux/`, `macos/`, `windows/`) need to be inside the `app/` package since that's the runnable app.

```bash
mv android app/android
mv ios app/ios
mv web app/web
mv linux app/linux
mv macos app/macos
mv windows app/windows
```

- [ ] **Step 9: Run build_runner for Drift codegen**

```bash
cd app && dart pub get && dart run build_runner build --delete-conflicting-outputs && cd ..
```

- [ ] **Step 10: Commit**

```bash
git add app/
git commit -m "feat: create app shell package (database, DI, router, scaffold)"
```

---

### Task 14: Create mollar_network library skeleton

**Files:**
- Create: `libraries/mollar_network/pubspec.yaml`
- Create: `libraries/mollar_network/lib/mollar_network.dart`

- [ ] **Step 1: Create skeleton**

```bash
mkdir -p libraries/mollar_network/lib/src
```

- [ ] **Step 2: Create pubspec.yaml**

```yaml
name: mollar_network
description: Network utilities and Dio configuration
publish_to: 'none'
version: 0.0.1

environment:
  sdk: ^3.11.0

dependencies:
  dio: ^5.8.0+1

dev_dependencies:
  flutter_test:
    sdk: flutter
  very_good_analysis: any

resolution: workspace
```

- [ ] **Step 3: Create empty barrel**

```dart
/// Mollar Network - Dio client config and interceptors.
///
/// This is a skeleton package. Add implementations as needed.
library mollar_network;
```

- [ ] **Step 4: Commit**

```bash
git add libraries/mollar_network/
git commit -m "feat: add mollar_network library skeleton"
```

---

### Task 15: Clean up old structure and verify

**Files:**
- Delete: old `lib/` directory at root
- Delete: old `test/` directory at root
- Delete: `pubspec.yaml.bak`
- Delete: `pubspec.lock` at root (each package gets its own)
- Keep: `melos.yaml`, `pubspec.yaml` (workspace root), `analysis_options.yaml`, `.gitignore`, `CLAUDE.md`, `docs/`

- [ ] **Step 1: Remove old directories**

```bash
rm -rf lib/ test/ pubspec.yaml.bak pubspec.lock
rm -f mollar_tpv.iml
rm -rf .dart_tool/ build/
```

- [ ] **Step 2: Update .gitignore**

Add entries for Melos-generated files if not already present:

```
# Melos
.melos/
```

- [ ] **Step 3: Run melos bootstrap**

```bash
melos bootstrap
```

This resolves all workspace dependencies and creates symlinks.

- [ ] **Step 4: Run full code generation**

```bash
melos run generate
```

- [ ] **Step 5: Run analysis**

```bash
melos run analyze
```

Fix any import issues that surface.

- [ ] **Step 6: Run all tests**

```bash
melos run test
```

Fix any test failures.

- [ ] **Step 7: Commit clean state**

```bash
git add -A
git commit -m "chore: remove old single-package structure, verify monorepo"
```

---

### Task 16: Update spec with mollar_invoice_domain addition

**Files:**
- Modify: `docs/superpowers/specs/2026-03-23-melos-monorepo-modularization-design.md`

- [ ] **Step 1: Update the spec**

Add `mollar_invoice_domain` to the monorepo layout, dependency graph, and package contents sections. Update the note about invoice domain being private — it's now shared because `feature_pos` needs `IssueInvoiceUseCase` and `Invoice` types.

- [ ] **Step 2: Commit**

```bash
git add docs/superpowers/specs/
git commit -m "docs: update spec with mollar_invoice_domain and cross-feature resolution"
```

---

### Task 17: Update CLAUDE.md for monorepo

**Files:**
- Modify: `CLAUDE.md`

- [ ] **Step 1: Update project structure section**

Update the CLAUDE.md to reflect the new monorepo structure, package names, and dependency rules. Add notes about:
- Where each type of file goes
- The `melos run` commands
- The "features never import features" rule (with the tech debt exception)
- How to create a new feature package

- [ ] **Step 2: Commit**

```bash
git add CLAUDE.md
git commit -m "docs: update CLAUDE.md for Melos monorepo structure"
```
