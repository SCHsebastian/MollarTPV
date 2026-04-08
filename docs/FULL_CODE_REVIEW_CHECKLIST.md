# Full Code Review Checklist — MollarTPV

> Each item is **self-contained**. An agent can execute it by reading only the files mentioned, without prior project context. Mark items `[x]` when reviewed.

---

## 1. Architecture & Dependency Rules

### 1.1 Feature-to-Feature imports (FORBIDDEN)
- [ ] **Scan every `import` in `features/feature_catalog/lib/`** — no import must reference another `features/*` package (except known tech debt: `feature_pos` → `feature_catalog`).
- [ ] **Scan every `import` in `features/feature_client/lib/`** — no import must reference another `features/*` package.
- [ ] **Scan every `import` in `features/feature_invoice/lib/`** — no import must reference another `features/*` package.
- [ ] **Scan every `import` in `features/feature_settings/lib/`** — no import must reference another `features/*` package.
- [ ] **Scan every `import` in `features/feature_pos/lib/`** — the only allowed cross-feature import is `feature_catalog`. Flag any others.

### 1.2 Core packages must not import features or app
- [ ] **Scan every `import` in `core/*/lib/`** — no import must reference `features/*` or `app/`.

### 1.3 Libraries must not import core, features, or app
- [ ] **Scan every `import` in `libraries/*/lib/`** — no import must reference `core/*`, `features/*`, or `app/`.

### 1.4 Barrel file exports are minimal
- [ ] **Read each `features/feature_*/lib/feature_*.dart` barrel file** — it should ONLY export: DI registration, routes, Drift tables/database, and BLoC classes. Domain models should NOT be exported from features (they live in `core/*_domain`).

---

## 2. State Management Patterns

### 2.1 Screen BLoCs use single data class (not sealed)
- [ ] **Read all `*_state.dart` files in `features/feature_catalog/lib/src/presentation/`** — state must be a single `Equatable` data class with a `Status` enum (`initial`, `loading`, `success`, `failure`), NOT a sealed class hierarchy. Check for `copyWith`.
- [ ] **Read all `*_state.dart` files in `features/feature_client/lib/src/presentation/`** — same check.
- [ ] **Read all `*_state.dart` files in `features/feature_invoice/lib/src/presentation/`** — same check.
- [ ] **Read all `*_state.dart` files in `features/feature_pos/lib/src/presentation/`** — same check.
- [ ] **Read all `*_state.dart` files in `features/feature_settings/lib/src/presentation/`** — same check.

### 2.2 Screen BLoCs use freezed events
- [ ] **Read all `*_event.dart` files across `features/*/lib/src/presentation/`** — events should use `@freezed` annotation from the `freezed` package. Check for `@freezed` or `@Freezed()`.

### 2.3 Form Cubits use Cubit (not Bloc) + Formz
- [ ] **Read all `*_form_cubit.dart` or `*_form_state.dart` files across `features/*/lib/src/presentation/`** — form state management must use `Cubit<State>` (not `Bloc<Event, State>`). State must contain `FormzInput` fields and a `FormzSubmissionStatus`. Validation must delegate to domain Value Objects via `create().fold(...)`.

### 2.4 BLoC fold pattern
- [ ] **Read all `*_bloc.dart` and `*_cubit.dart` files across `features/*/lib/src/presentation/`** — when calling use cases, the result (`Either<Failure, T>`) must be handled with `fold()`. Look for raw `.right` / `.left` access or missing error handling.

---

## 3. Dependency Injection

### 3.1 BLoCs and Cubits registered as factories
- [ ] **Read all `di/` files in each feature (`features/*/lib/src/di/`)** — every BLoC and Cubit registration must use `sl.registerFactory(...)`, NOT `registerSingleton` or `registerLazySingleton`.

### 3.2 DI wiring completeness
- [ ] **Read `app/lib/src/di/injection.dart`** and cross-reference with each feature's `di/` folder — every feature's `registerXxxFeature(GetIt sl)` must be called. Check registration order: settings before invoice.

### 3.3 No direct instantiation of BLoCs outside DI
- [ ] **Search `features/*/lib/src/presentation/` and `app/lib/` for direct BLoC/Cubit constructors** (e.g., `MyBloc(...)` or `MyCubit(...)`) outside of DI registration files and test files. BLoCs should be obtained from `GetIt`, not manually constructed in widgets.

---

## 4. Database (Drift)

### 4.1 All feature tables registered in AppDatabase
- [ ] **Read `app/lib/src/database/app_database.dart`** — it must include ALL Drift tables from every feature. Cross-reference by reading each feature's `data/tables/` directory and checking every table class is listed in `AppDatabase`'s `@DriftDatabase(tables: [...])`.

### 4.2 DAOs typed against GeneratedDatabase
- [ ] **Read all DAO files (`*_dao.dart` or `*_datasource.dart`) in `features/*/lib/src/data/`** — constructor/field types must reference `GeneratedDatabase` (not `AppDatabase` directly), enabling injection flexibility and isolated testing.

### 4.3 UTC storage and local-time conversion
- [ ] **Read all Drift table definitions (`*_table.dart`) and repository implementations (`*_repository_impl.dart`) across `features/*/lib/src/data/`** — DateTime columns should store UTC. When reading dates for display or hash computation, verify conversion to local time where required.

### 4.4 Generated files are gitignored
- [ ] **Read `.gitignore` at project root** — confirm `*.freezed.dart`, `*.g.dart`, and `*.drift.dart` patterns are ignored.

---

## 5. Error Handling

### 5.1 Either<Failure, T> used consistently
- [ ] **Read all repository implementations (`*_repository_impl.dart`) in `features/*/lib/src/data/repositories/`** — every public method must return `Either<Failure, T>`. No raw exceptions should escape; all should be caught and wrapped in `Failure` subtypes.

### 5.2 Use case signatures
- [ ] **Read all use case files in `features/*/lib/src/domain/usecases/` and `core/*/lib/src/usecases/`** — each must extend `UseCase<Output, Params>` from `mollar_core`. Check return type is `Future<Either<Failure, Output>>`.

### 5.3 Failure sealed class usage
- [ ] **Read `core/mollar_core/lib/src/failures/`** — `Failure` should be a sealed class. Check that all feature code uses the defined subtypes (`ServerFailure`, `CacheFailure`, `ValidationFailure`) and doesn't create ad-hoc failure types outside this hierarchy.

---

## 6. Verifactu Invoice Hash Chain (Security-Critical)

### 6.1 SHA-256 hash computation correctness
- [ ] **Read `core/mollar_invoice_domain/lib/src/services/` (hash-related files)** — verify: monetary values use `.toStringAsFixed(2)`, dates use `DD-MM-YYYY` format (zero-padded), hash chain references previous invoice's hash, SHA-256 is the algorithm used.

### 6.2 DateTime handling in hash input
- [ ] **Read the hash computation code in `core/mollar_invoice_domain/`** — all DateTime values must be converted to local time BEFORE being formatted for hash input (Drift stores UTC).

### 6.3 Hash chain integrity
- [ ] **Read `VerifyHashChainUseCase` (or equivalent) in `core/mollar_invoice_domain/`** — it must detect broken links in the hash chain. Verify it iterates invoices in order and recomputes each hash comparing against stored value.

### 6.4 Hash chain is per-series
- [ ] **Read the hash chain logic** — verify that the chain is scoped per invoice series, not global. Each series should have its own independent chain.

---

## 7. Value Objects & Domain Validation

### 7.1 Value Objects use factory create() pattern
- [ ] **Read all files in `core/mollar_catalog_domain/lib/src/value_objects/`** — each VO must have a `create()` factory that returns `Either<Failure, VO>`. No raw constructors should be publicly accessible for VOs requiring validation.
- [ ] **Read all files in `core/mollar_client_domain/lib/src/value_objects/`** — same check.
- [ ] **Read all files in `core/mollar_invoice_domain/lib/src/value_objects/`** — same check.
- [ ] **Read all files in `core/mollar_core/lib/src/value_objects/`** — same check.

### 7.2 FormzInputs delegate to domain VOs
- [ ] **Read all `*_input.dart` files in `features/*/lib/src/presentation/`** — each `FormzInput.validator()` must call the corresponding VO's `create().fold(...)`. Zero validation logic should live in the input itself.

---

## 8. Routing

### 8.1 Routes use URI paths
- [ ] **Read all `routes/` files in `features/*/lib/src/routes/`** — route paths must be URI-style strings (e.g., `/catalog`, `/clients/:id`). BLoCs must be initialized inside route builders via `BlocProvider`.

### 8.2 Route composition in app
- [ ] **Read `app/lib/src/router/app_router.dart`** — verify it composes all feature routes (`XxxRoutes.routes`). No route should be defined here that belongs in a feature.

---

## 9. Localization

### 9.1 No hardcoded user-facing strings
- [ ] **Read all `*_page.dart` and `*_widget.dart` files in `features/feature_catalog/lib/src/presentation/`** — user-facing text must use `context.l10n.someKey`, not hardcoded strings. Flag any raw Spanish or English strings in UI code.
- [ ] **Read all `*_page.dart` and `*_widget.dart` files in `features/feature_client/lib/src/presentation/`** — same check.
- [ ] **Read all `*_page.dart` and `*_widget.dart` files in `features/feature_invoice/lib/src/presentation/`** — same check.
- [ ] **Read all `*_page.dart` and `*_widget.dart` files in `features/feature_pos/lib/src/presentation/`** — same check.
- [ ] **Read all `*_page.dart` and `*_widget.dart` files in `features/feature_settings/lib/src/presentation/`** — same check.

---

## 10. Testing

### 10.1 BLoC tests mock use cases, not repositories
- [ ] **Read all `*_bloc_test.dart` and `*_cubit_test.dart` in `features/*/test/presentation/`** — mocks should target use cases (not repositories or DAOs). Tests should assert state sequences using `bloc_test` + `mocktail`.

### 10.2 Repository tests use real in-memory Drift DB
- [ ] **Read all `*_repository_impl_test.dart` in `features/*/test/data/repositories/`** — tests must use `NativeDatabase.memory()` (real Drift in-memory DB), NOT mocked databases. Results should be asserted by folding `Either`.

### 10.3 Domain tests are pure unit tests
- [ ] **Read all test files in `core/*/test/`** — domain logic tests must be pure (no mocks, no DB, no DI). Entities and Value Objects tested with direct construction and assertion.

### 10.4 Test coverage gaps
- [ ] **List all Dart source files in `core/mollar_device_domain/lib/`** and verify whether tests exist in `core/mollar_device_domain/test/`. Report missing coverage.
- [ ] **List all Dart source files in `core/mollar_l10n/lib/`** and verify whether tests exist. Report missing coverage.
- [ ] **List all Dart source files in `libraries/mollar_network/lib/`** and verify whether tests exist. Report missing coverage.

---

## 11. Code Quality & Dart Idioms

### 11.1 No unused imports
- [ ] **Run static analysis** across all packages (or read `analysis_options.yaml` and check for `unused_import` rule). Verify no file has unused imports.

### 11.2 Consistent use of `const` constructors
- [ ] **Spot-check 5 widget files in `core/mollar_design_system/lib/src/`** — widget constructors that can be `const` should be `const`. Check for `const` keyword on stateless widget constructors.

### 11.3 No `print()` statements in production code
- [ ] **Search all `lib/` directories (excluding test/) for `print(` calls** — production code should use the project's logger, not raw `print()`.

### 11.4 Equatable props completeness
- [ ] **Read all `Equatable` state classes across `features/*/lib/src/presentation/`** — every field in the class must be included in the `props` list. A missing prop causes state comparison bugs.

---

## 12. Design System Consistency

### 12.1 Features use design system atoms/molecules
- [ ] **Read 3-5 page files from different features** — UI components (buttons, text fields, cards) should come from `mollar_design_system`, not raw Material widgets. Flag cases where `ElevatedButton`, `TextField`, `Card` etc. are used directly instead of design system wrappers.

### 12.2 Theme usage
- [ ] **Read `core/mollar_design_system/lib/src/theme/`** — verify a theme is defined. Then spot-check feature pages to ensure they use `Theme.of(context)` or design system tokens rather than hardcoded colors/sizes.

---

## 13. Environment & Configuration

### 13.1 No secrets in source code
- [ ] **Search all `lib/` directories for patterns**: API keys, tokens, passwords, connection strings. Look for: `apiKey`, `secret`, `password`, `token`, `Bearer `, base64-encoded strings, URLs with credentials.

### 13.2 Environment configs are consistent
- [ ] **Read `app/lib/main.dart`, `main_dev.dart`, `main_pre.dart`, `main_stage.dart`, `main_pro.dart`** — each must pass an `EnvironmentConfig`. Dev should enable `SeedService` + `DevSeedBloc`. Production must NOT enable dev tools.

### 13.3 .env files not committed
- [ ] **Read `.gitignore`** — `.env`, `.env.*` patterns must be present. Verify no `.env` file is tracked in git.

---

## 14. Event System

### 14.1 Domain events follow DDD_RULES.md patterns
- [ ] **Read `DDD_RULES.md` at project root** to understand the expected event pattern. Then read all `events/` directories in `core/*/lib/src/events/` — events must follow the documented 3-layer architecture (DomainEvent -> EventStore -> EventBus).

### 14.2 Event store implementation
- [ ] **Read `core/mollar_event_store/lib/`** — verify it persists events and supports replay. Check for proper serialization and ordering.

---

## 15. Sync & Network

### 15.1 Offline-first data flow
- [ ] **Read `libraries/mollar_sync/lib/`** — verify the sync mechanism: local DB is source of truth, sync pushes/pulls deltas, conflicts are handled. No feature should require network for basic CRUD.

### 15.2 Network error handling
- [ ] **Read `libraries/mollar_network/lib/`** — Dio client must have interceptors for: timeout handling, retry logic, error mapping to `Failure` types.

---

## How to Use This Checklist

1. **Pick any unchecked item** — it is fully self-contained.
2. **Read only the files mentioned** in that item.
3. **Report findings** as: PASS / FAIL + specific file:line references for issues.
4. **Mark `[x]`** when reviewed regardless of pass/fail.

Each item targets a single concern. No item depends on the result of another.
