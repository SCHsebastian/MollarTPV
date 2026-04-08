# Full Code Review Report — MollarTPV

> **Date:** 2026-04-08
> **Branch:** `feat/mvp-polish-empty-states-confirmations-snackbars`
> **Reviewed against:** `docs/FULL_CODE_REVIEW_CHECKLIST.md`

---

## Scorecard

| # | Section | Result | Issues |
|---|---------|--------|--------|
| 1 | Architecture & Dependency Rules | **FAIL** | `mollar_sync` imports core; barrel files over-export |
| 2 | State Management Patterns | **FAIL** | `PaymentState` and `CartState` use freezed instead of Equatable+Status |
| 3 | Dependency Injection | **FAIL** | `CartBloc` is lazySingleton; `PaymentBloc` not in DI |
| 4 | Database (Drift) | **PASS** | All tables registered, DAOs use GeneratedDatabase, UTC correct |
| 5 | Error Handling | **FAIL** | `VerifyHashChainUseCase` doesn't extend `UseCase` base |
| 6 | Verifactu Hash Chain | **PASS** | SHA-256, date format, per-series chain, integrity verification — all correct |
| 7 | Value Objects & Domain Validation | **PASS** | All VOs use `create()` pattern, FormzInputs delegate properly |
| 8 | Routing | **PASS** | URI paths, BlocProviders in builders, routes composed in app |
| 9 | Localization | **FAIL** | Hardcoded strings in invoice list, sync indicator, design system |
| 10 | Testing | **FAIL** | 3 packages have zero tests; significant BLoC/repo test gaps |
| 11 | Code Quality & Dart Idioms | **PASS** | Lints enabled, const constructors, no print(), Equatable props complete |
| 12 | Design System Consistency | **FAIL** | Raw TextField/ElevatedButton in 5+ locations |
| 13 | Environment & Configuration | **PASS** | No secrets in source, env configs consistent, .env gitignored |
| 14 | Event System | **PASS** | DDD 3-layer events implemented, EventStore persists + replays |
| 15 | Sync & Network | **FAIL** | MollarDio lacks retry interceptor and Failure mapping |

**Overall: 7 PASS / 8 FAIL**

---

## Section 1: Architecture & Dependency Rules

### 1.1 Feature-to-Feature imports (FORBIDDEN)
**PASS**

All five feature packages scanned. No forbidden cross-feature imports. `feature_pos` only imports `feature_catalog` (documented tech debt).

### 1.2 Core packages must not import features or app
**PASS**

All 9 core packages clean — no imports of `features/*` or `app/`.

### 1.3 Libraries must not import core, features, or app
**FAIL**

`libraries/mollar_sync` imports core packages in 7+ files:
- `sync_scheduler.dart:3` — `mollar_core`
- `hub_elector.dart:3` — `mollar_core`
- `device_registry.dart:3` — `mollar_device_domain`
- `device_info.dart:1` — `mollar_device_domain`
- `sync_server.dart:4-5` — both `mollar_core` and `mollar_device_domain`
- `permission_guard.dart:1` — `mollar_device_domain`
- `sync_engine.dart:3` — `mollar_core`

**Recommendation:** `mollar_sync` should be reclassified as a `core/` package, or its dependencies on `mollar_core`/`mollar_device_domain` need to be abstracted behind interfaces.

### 1.4 Barrel file exports are minimal
**FAIL** (low severity)

All feature barrel files except `feature_catalog` export presentation pages/widgets beyond the "only DI, routes, tables, BLoC" rule:
- **feature_client** — exports `ClientListPage`, `ClientPickerPage`
- **feature_invoice** — exports `AeatCertificateService`, `SubmissionQueueManager`, `PaymentBottomSheet`, `SyncStatusIndicator`
- **feature_pos** — exports `PosPage`, `AdhocItemSheet`, `ComplementSelectionSheet`
- **feature_settings** — exports `BusinessSettingsPage`, `DeviceManagementPage`, `SettingsHubPage`

Root cause: client, settings, and pos route files only export path constants — the actual `GoRoute` builders live in `app_router.dart`, which needs page classes. This is a structural inconsistency (catalog and invoice define complete route builders in their feature packages).

---

## Section 2: State Management Patterns

### 2.1 Screen BLoCs use single data class (not sealed)
**FAIL**

9/11 state classes follow the Equatable + Status enum pattern correctly. Two deviations:

- `payment_state.dart` — uses `@freezed` instead of Equatable + Status enum. No `PaymentStatus` enum exists.
- `cart_state.dart` — uses `@freezed` with boolean flags (`isProcessing`) instead of Equatable + `CartStatus` enum.

**Note:** Per CLAUDE.md migration rule, these should be migrated during dedicated cleanup passes, not during feature work.

### 2.2 Screen BLoCs use freezed events
**PASS**

All 10 `*_event.dart` files use `@freezed`.

### 2.3 Form Cubits use Cubit (not Bloc) + Formz
**PASS**

`ClientFormCubit` correctly uses `Cubit<ClientFormState>` with `FormzInput` fields, `FormzSubmissionStatus`, and delegates validation to domain VOs.

### 2.4 BLoC fold pattern
**PASS**

All BLoCs use `fold()` on `Either<Failure, T>`. No raw `.right`/`.left` access found.

Minor notes:
- `SyncStatusBloc._onRetry` discards the retry result (swallowed error), but immediately reloads status with proper `fold()`.
- `ProductBloc._onCreate` uses `isLeft()` guard before `fold()` — functionally correct but stylistically inconsistent.

---

## Section 3: Dependency Injection

### 3.1 BLoCs and Cubits registered as factories
**FAIL**

- `pos_injection.dart:9` — `CartBloc` registered as `registerLazySingleton` instead of `registerFactory`. This means state persists across navigations and is never disposed.
- All other BLoCs/Cubits correctly use `registerFactory`.

### 3.2 DI wiring completeness
**PASS**

All 5 features registered in correct order in `injection.dart`: settings (line 66) → client (69) → invoice (72) → catalog (75) → pos (78).

### 3.3 No direct instantiation of BLoCs outside DI
**FAIL**

- `payment_bottom_sheet.dart:58` — `PaymentBloc(total: total)` directly instantiated in widget. Not registered in DI at all. Takes a runtime parameter (`total`), which complicates factory registration.
- All other BLoCs obtained via `GetIt.instance<XxxBloc>()`.

---

## Section 4: Database (Drift)

### 4.1 All feature tables registered in AppDatabase
**PASS**

All 13 tables from all features + event store registered in `app_database.dart`.

### 4.2 DAOs typed against GeneratedDatabase
**PASS**

All 7 DAOs use `GeneratedDatabase` — none reference `AppDatabase` directly.

### 4.3 UTC storage and local-time conversion
**PASS**

Drift stores UTC by default. `.toLocal()` correctly applied before hash computation in:
- `invoice_repository_impl.dart:260`
- `invoice_hash_repository_impl.dart:35`
- `verifactu_timestamp.dart:17`

### 4.4 Generated files are gitignored
**PASS**

`.gitignore` includes `*.freezed.dart`, `*.g.dart`, `*.drift.dart`.

---

## Section 5: Error Handling

### 5.1 Either<Failure, T> used consistently
**PASS**

All 8 repository implementations return `Either<Failure, T>`. All exceptions caught and wrapped in `CacheFailure` or `ValidationFailure`.

### 5.2 Use case signatures
**FAIL**

- `verify_hash_chain_use_case.dart:36` — `VerifyHashChainUseCase` does NOT extend `UseCase<Output, Params>`. It's a plain class with `verify()` and `verifyAll()` methods. Likely because it has two public methods (single-series and all-series), which doesn't fit the single `call()` contract.
- All other 21 use cases correctly extend `UseCase<Output, Params>`.

### 5.3 Failure sealed class usage
**PASS**

`Failure` is a sealed class with 3 subtypes: `ServerFailure`, `CacheFailure`, `ValidationFailure`. No ad-hoc failure types anywhere. Feature validation errors passed as `Enum code` to `ValidationFailure`.

---

## Section 6: Verifactu Invoice Hash Chain (Security-Critical)

### 6.1 SHA-256 hash computation correctness
**PASS**

Verified in `invoice_hash_service.dart`:
- SHA-256 via `crypto` package
- Monetary values use canonical 2-decimal formatting
- Dates use `DD-MM-YYYY` zero-padded format
- Hash chain references previous hash via `&Huella=$previousHash`
- Alta and Anulacion formulas match Orden HAC/1177/2024

### 6.2 DateTime handling in hash input
**PASS**

- At issuance: `DateTime.now()` (already local) — correct
- At void/verification: `.toLocal()` applied before hash — correct
- `VerifactuTimestamp.format()` calls `.toLocal()` explicitly

### 6.3 Hash chain integrity
**PASS**

`VerifyHashChainUseCase` detects: sequence gaps, previousHash discontinuity, and hash recomputation mismatches. Iterates in `sequenceNumber` ascending order. `verifyAll()` verifies each series independently.

### 6.4 Hash chain is per-series
**PASS**

Composite primary key `{seriesPrefix, sequenceNumber}` in InvoiceHashes table. All hash lookups, insertions, and verifications scoped by `seriesPrefix`.

---

## Section 7: Value Objects & Domain Validation

### 7.1 Value Objects use factory create() pattern
**PASS**

All VOs across all 4 domain packages use `create()` (or `parse()` for `SpanishTaxId`) returning `Either<ValidationFailure, VO>` with private constructors and `fromTrusted()` for DB reads.

### 7.2 FormzInputs delegate to domain VOs
**PASS**

All 4 FormzInput classes (`NifInput`, `NameInput`, `EmailInput`, `PhoneInput`) delegate to their corresponding VO's `create().fold(...)` with zero local validation logic.

---

## Section 8: Routing

### 8.1 Routes use URI paths
**PASS**

All route paths are URI-style. BLoCs initialized via `BlocProvider` with `GetIt.instance` inside route builders.

**Note:** `feature_client` and `feature_settings` route files export only path constants (not GoRoute builders), creating a structural inconsistency with `feature_catalog` and `feature_invoice` which export complete route builders.

### 8.2 Route composition in app
**PASS**

`app_router.dart` composes routes from all features. No feature-owned route defined exclusively in the app.

---

## Section 9: Localization

### 9.1 No hardcoded user-facing strings
**FAIL**

Most strings use `context.l10n`. Hardcoded violations found:

| File | Line | String | Severity |
|------|------|--------|----------|
| `invoice_list_page.dart` | 235 | `'F1'` / `'F2'` | Medium |
| `sync_status_indicator.dart` | 36 | `'Error'` | Medium |
| `mollar_summary_card.dart` | 46, 62 | `'TOTAL A PAGAR'`, `'Subtotal'` | High (design system) |

Borderline (acceptable): `'AEAT'` (institutional acronym), language endonyms in `_localeLabel`.

---

## Section 10: Testing

### 10.1 BLoC tests mock use cases, not repositories
**PASS** (with gaps)

All existing BLoC tests correctly mock use cases. **Missing tests:**
- `InvoiceDetailBloc`, `InvoiceListBloc`, `RectificativaBloc`, `SyncStatusBloc` — no test files
- `ClientFormCubit` — no test file

### 10.2 Repository tests use real in-memory Drift DB
**PASS** (with gaps)

Existing tests use `NativeDatabase.memory()`. **Missing tests:**
- `ClientRepositoryImpl`, `BusinessConfigRepositoryImpl`, `InvoiceRepositoryImpl` (only hash integration test), `SubmissionRepositoryImpl`, `InvoiceHashRepositoryImpl`

### 10.3 Domain tests are pure unit tests
**PASS**

All domain tests in `core/*/test/` are pure — no mocks, no DB, no DI. Use case tests appropriately mock repository interfaces (ports).

### 10.4 Test coverage gaps
**FAIL**

| Package | Source files | Tests |
|---------|-------------|-------|
| `core/mollar_device_domain` | 2 entities + 1 repo interface | **NONE** |
| `core/mollar_l10n` | 1 extension + 4 generated files | **NONE** |
| `libraries/mollar_network` | 3 source files | **NONE** |

---

## Section 11: Code Quality & Dart Idioms

### 11.1 No unused imports
**PASS** — `very_good_analysis` enables `unused_import` by default. Active project-wide.

### 11.2 Consistent use of const constructors
**PASS** — All 5 spot-checked design system widgets use `const` constructors.

### 11.3 No print() statements in production code
**PASS** — Only `print()` calls are in `ConsoleLogger` (the project's logger implementation).

### 11.4 Equatable props completeness
**PASS** — All 9 Equatable state classes have complete props lists matching their fields.

---

## Section 12: Design System Consistency

### 12.1 Features use design system atoms/molecules
**FAIL**

Raw Material widgets used instead of design system wrappers:

| Widget | Locations |
|--------|-----------|
| `TextField` | client_list_page:127, client_picker_page:79, rectificativa_page:663/678, adhoc_item_sheet:83/94 |
| `ElevatedButton` | invoice_list_page:68/93, invoice_detail_content:49/364/373/415/425 |

`MollarSummaryCard` organism exists but is unused (cart builds its own `_CartSummary`).

### 12.2 Theme usage
**PASS**

Theme well-defined with Material 3 ColorScheme + custom typography. Feature pages consistently use `Theme.of(context)`. Minor exceptions for semantic status colors (`Colors.green/red/orange` in sync indicators) are acceptable.

---

## Section 13: Environment & Configuration

### 13.1 No secrets in source code
**PASS** — Certificate password uses `String.fromEnvironment('AEAT_CERT_PASSWORD')`. Cert assets gitignored.

### 13.2 Environment configs are consistent
**PASS** — All 5 entry points pass correct `AppEnvironment`. Dev-only tools properly gated. Prod logging disabled.

**Advisory:** Production `aeatQrBaseUrl` still points to pre-production URL (`prewww2.aeat.es`) — must be updated before go-live.

### 13.3 .env files not committed
**PASS** — `.env*` in `.gitignore`. None tracked.

---

## Section 14: Event System

### 14.1 Domain events follow DDD_RULES.md patterns
**PASS** — 3-layer architecture implemented: DomainEvent base class, concrete events with `toPayload()` + `reconstruct()`, EventStore persistence, EventBus pub/sub.

### 14.2 Event store implementation
**PASS** — `DriftEventStore` persists, serializes, orders by `occurredAt`, supports replay via `getUndispatched()` + `markDispatched()`.

---

## Section 15: Sync & Network

### 15.1 Offline-first data flow
**PASS** — LAN P2P sync via `mollar_sync`: local DB is source of truth, delta-based transfer, last-write-wins merge, hub/client discovery, 15-second sync cycle.

### 15.2 Network error handling
**FAIL**

`mollar_dio.dart` is a minimal wrapper:
- **Timeouts:** present (30s connect/receive/send) — OK
- **Retry logic:** MISSING — no retry interceptor
- **Error mapping:** MISSING — no interceptor to catch `DioException` and map to `Failure`
- Only a `LogInterceptor` is configured (non-prod)

---

## Priority Summary

### High Priority
| # | Issue | Location |
|---|-------|----------|
| 1 | `CartBloc` registered as lazySingleton (stale state risk) | `pos_injection.dart:9` |
| 2 | `MollarDio` lacks retry + Failure mapping interceptors | `mollar_dio.dart` |
| 3 | Hardcoded Spanish in design system organism | `mollar_summary_card.dart:46` |

### Medium Priority
| # | Issue | Location |
|---|-------|----------|
| 4 | `mollar_sync` violates library dependency rules | `libraries/mollar_sync/lib/` |
| 5 | `PaymentBloc` not in DI, directly instantiated | `payment_bottom_sheet.dart:58` |
| 6 | `PaymentState`/`CartState` use freezed, not Equatable+Status | Section 2.1 |
| 7 | `VerifyHashChainUseCase` doesn't extend `UseCase` base | `verify_hash_chain_use_case.dart:36` |
| 8 | Hardcoded strings in invoice UI | Section 9.1 |
| 9 | Raw TextField/ElevatedButton instead of design system | Section 12.1 |
| 10 | Production AEAT URL still points to pre-production | `environment_config.dart` |

### Low Priority (Test Gaps)
| # | Issue |
|---|-------|
| 11 | Zero tests: `mollar_device_domain`, `mollar_l10n`, `mollar_network` |
| 12 | Missing BLoC tests: 4 invoice BLoCs + ClientFormCubit |
| 13 | Missing repo tests: 5 repository implementations |
| 14 | Barrel files over-export pages/widgets (structural) |
| 15 | Inconsistent route definition pattern (constants vs full GoRoute) |
