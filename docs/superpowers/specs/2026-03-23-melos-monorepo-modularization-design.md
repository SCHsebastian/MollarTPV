# Melos Monorepo Modularization Design

**Date:** 2026-03-23
**Status:** Approved

## Goal

Restructure the Mollar TPV project from a single Flutter package into a Melos monorepo with separated packages to:

1. **Reusability** — full features (domain + data + presentation) can be dropped into other apps
2. **Compile-time enforcement** — features cannot import each other; the Dart analyzer catches violations
3. **Structural consistency** — match the monorepo patterns used in AAA Flutter projects (Google I/O, Superlist, Very Good Ventures)

## Monorepo Layout

```
mollar_tpv/                          # git root
├── melos.yaml                       # workspace config
│
├── core/                            # shared packages (no feature logic)
│   ├── mollar_core/                 # Failure, UseCase base, IvaType, SpanishTaxId
│   ├── mollar_catalog_domain/       # Product, Category + repository interfaces
│   ├── mollar_client_domain/        # Client + repository interface
│   ├── mollar_business_domain/      # BusinessConfig + repository interface
│   └── mollar_design_system/        # atoms, molecules, organisms, theme
│
├── features/                        # feature packages
│   ├── feature_catalog/             # implements mollar_catalog_domain
│   ├── feature_client/              # implements mollar_client_domain
│   ├── feature_invoice/             # depends on catalog_domain + client_domain
│   ├── feature_pos/                 # depends on catalog_domain + client_domain
│   └── feature_settings/            # implements mollar_business_domain
│
├── libraries/                       # 3rd-party wrappers, utilities (future)
│   └── mollar_network/              # example: Dio client config, interceptors
│
└── app/                             # the runnable Flutter app (shell)
    ├── lib/
    │   ├── main.dart
    │   ├── di/injection.dart
    │   ├── router/app_router.dart
    │   ├── database/app_database.dart
    │   └── scaffold/
    ├── test/
    └── pubspec.yaml
```

## Dependency Rules

```
app ──→ all features, all core, all libraries

feature_catalog   ──→ mollar_core, mollar_catalog_domain
feature_client    ──→ mollar_core, mollar_client_domain
feature_invoice   ──→ mollar_core, mollar_catalog_domain, mollar_client_domain
feature_pos       ──→ mollar_core, mollar_catalog_domain, mollar_client_domain
feature_settings  ──→ mollar_core, mollar_business_domain

mollar_catalog_domain  ──→ mollar_core
mollar_client_domain   ──→ mollar_core
mollar_business_domain ──→ mollar_core
mollar_design_system   ──→ (flutter SDK only, no mollar deps)

features/* → core/*         ✅
features/* → libraries/*    ✅
core/*     → libraries/*    ✅
libraries/* → (external deps only)

features/* ✗→ features/*    ❌ NEVER (compiler-enforced)
```

## Package Contents

### core/mollar_core

Truly cross-cutting types with no feature-specific logic.

```
mollar_core/
├── lib/
│   ├── mollar_core.dart              # barrel export
│   └── src/
│       ├── failures/failure.dart
│       ├── enums/iva_type.dart
│       ├── value_objects/spanish_tax_id.dart
│       ├── converters/spanish_tax_id_converter.dart
│       └── usecases/use_case.dart
├── test/
└── pubspec.yaml                      # depends on: fpdart, freezed_annotation
```

### core/mollar_catalog_domain

Shared domain contracts for catalog data (Product, Category). Any feature that needs product/category data depends on this — not on `feature_catalog`.

```
mollar_catalog_domain/
├── lib/
│   ├── mollar_catalog_domain.dart    # barrel export
│   └── src/
│       ├── entities/
│       │   ├── product.dart
│       │   └── category.dart
│       └── repositories/
│           ├── product_repository.dart
│           └── category_repository.dart
├── test/
└── pubspec.yaml                      # depends on: mollar_core, fpdart
```

### core/mollar_client_domain

Shared domain contracts for client data.

```
mollar_client_domain/
├── lib/
│   ├── mollar_client_domain.dart
│   └── src/
│       ├── entities/client.dart
│       └── repositories/client_repository.dart
├── test/
└── pubspec.yaml                      # depends on: mollar_core, fpdart
```

### core/mollar_business_domain

Shared domain contracts for business configuration.

```
mollar_business_domain/
├── lib/
│   ├── mollar_business_domain.dart
│   └── src/
│       ├── entities/business_config.dart
│       └── repositories/business_config_repository.dart
├── test/
└── pubspec.yaml                      # depends on: mollar_core, fpdart
```

### core/mollar_design_system

The Mollar UI kit — reusable across any app.

```
mollar_design_system/
├── lib/
│   ├── mollar_design_system.dart
│   └── src/
│       ├── atoms/
│       ├── molecules/
│       ├── organisms/
│       ├── theme/
│       └── previews/
├── test/
└── pubspec.yaml                      # depends on: flutter SDK, google_fonts
```

### Feature Package Internal Structure

Each feature follows the same pattern. Example with `feature_catalog`:

```
feature_catalog/
├── lib/
│   ├── feature_catalog.dart          # barrel export (DI, routes, tables only)
│   └── src/
│       ├── data/
│       │   ├── datasources/
│       │   ├── repositories/         # ProductRepositoryImpl, CategoryRepositoryImpl
│       │   └── tables/               # Drift table definitions
│       ├── domain/
│       │   └── usecases/             # GetProducts, CreateProduct, etc.
│       ├── presentation/
│       │   ├── bloc/
│       │   ├── pages/
│       │   └── widgets/
│       ├── di/catalog_injection.dart
│       └── routes/catalog_routes.dart
├── test/
└── pubspec.yaml                      # depends on: mollar_core, mollar_catalog_domain, drift, flutter_bloc
```

**Barrel export policy:** Features expose only what the app shell needs:

```dart
// feature_catalog.dart
export 'src/di/catalog_injection.dart';
export 'src/routes/catalog_routes.dart';
export 'src/data/tables/catalog_tables.dart'; // for AppDatabase assembly
```

Everything under `src/` is package-private. Blocs, pages, widgets, use cases — all hidden.

### libraries/ (Future Pattern)

The `libraries/` folder holds reusable wrappers that are NOT Mollar-specific. Example:

```
mollar_network/
├── lib/
│   ├── mollar_network.dart
│   └── src/
│       ├── dio_client.dart           # pre-configured Dio instance
│       ├── interceptors/
│       │   ├── auth_interceptor.dart
│       │   └── logging_interceptor.dart
│       └── api_exception.dart
├── test/
└── pubspec.yaml                      # depends on: dio (external only)
```

Libraries have NO dependencies on mollar packages — only external pub dependencies.

### app/ (Shell)

The only runnable Flutter package. Assembles everything.

```
app/
├── lib/
│   ├── main.dart
│   ├── di/injection.dart             # registers all feature DI + wires repo impls to interfaces
│   ├── router/
│   │   ├── app_router.dart           # assembles all feature routes
│   │   └── onboarding_guard.dart
│   ├── database/
│   │   └── app_database.dart         # @DriftDatabase with ALL feature tables
│   ├── scaffold/
│   │   ├── app_scaffold.dart
│   │   ├── navigation_config.dart
│   │   └── navigation_state.dart
│   └── app.dart
├── test/
└── pubspec.yaml                      # depends on ALL packages
```

## How Cross-Feature Communication Works

Features never import each other. They share data through domain packages and DI.

**Example: feature_pos needs products (owned by feature_catalog)**

1. `feature_pos` depends on `mollar_catalog_domain` (the interface package)
2. `feature_pos` uses `ProductRepository` (the interface) in its blocs/use cases
3. `feature_catalog` implements `ProductRepositoryImpl`
4. `app/di/injection.dart` wires the implementation to the interface via GetIt:

```dart
// app/di/injection.dart
sl.registerLazySingleton<ProductRepository>(
  () => ProductRepositoryImpl(db: sl<AppDatabase>()),
);
```

5. `feature_pos` gets the repository from GetIt — it has no idea the impl lives in `feature_catalog`

## Database Assembly (Drift)

`AppDatabase` lives in `app/` and imports table definitions from all features:

```dart
// app/database/app_database.dart
import 'package:feature_catalog/feature_catalog.dart';    // exports tables
import 'package:feature_client/feature_client.dart';
import 'package:feature_invoice/feature_invoice.dart';
import 'package:feature_settings/feature_settings.dart';

@DriftDatabase(tables: [Products, Categories, Clients, Invoices, InvoiceLineItems, BusinessConfigs])
class AppDatabase extends _$AppDatabase { ... }
```

Features export their Drift table classes through their barrel files but never instantiate a database.

## Melos Configuration

```yaml
# melos.yaml (at git root)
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
  format:check:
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

## Migration Strategy

This is a **big-bang refactor** (app is small enough). The sequence:

1. Create the folder structure and all `pubspec.yaml` files
2. Move `mollar_core` files (failures, enums, value objects, use_case base)
3. Create domain packages (move entities + repository interfaces)
4. Move features (data, presentation, di, routes — updating imports)
5. Move design system
6. Create app shell (database, DI, router, main.dart)
7. Set up `melos.yaml` at root
8. Run `melos bootstrap` + `melos run generate` + `melos run test`
9. Delete old root-level `lib/`, `test/`, `pubspec.yaml` (replaced by app's)
