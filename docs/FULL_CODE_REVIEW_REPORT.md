# Full Code Review Report — MollarTPV

**Date:** 2026-04-05
**Scope:** 15 categories, 58 review items, ~324 Dart files across 17 packages

---

## Executive Summary

| Category | Result | Critical Issues |
|----------|--------|----------------|
| 1. Architecture & Dependencies | PARTIAL FAIL | `mollar_sync` imports `mollar_core`; 4/5 barrel files over-export |
| 2. State Management | PARTIAL FAIL | 2 states use freezed instead of Equatable; 1 discarded Either result |
| 3. Dependency Injection | PARTIAL FAIL | `CartBloc` singleton; `PaymentBloc` not in DI |
| 4. Database (Drift) | FAIL | 34 generated files tracked in git |
| 5. Error Handling | PASS (1 minor) | `VerifyHashChainUseCase` doesn't extend `UseCase` base |
| 6. Verifactu Hash Chain | **FAIL (BUG)** | **Missing `.toLocal()` in voidInvoice — legally non-compliant** |
| 7. Value Objects & Domain | PASS | Clean implementation |
| 8. Routing | PARTIAL FAIL | Client & Settings routes defined inline in app_router |
| 9. Localization | FAIL | ~31 hardcoded strings across 3 features |
| 10. Testing | FAIL | 6 repos untested; 3 packages with 0 tests |
| 11. Code Quality | PASS (1 minor) | 2 unused production imports |
| 12. Design System | FAIL | `MollarButton` is dead code; ~40+ raw Material buttons |
| 13. Environment & Secrets | PASS | Minor: add `.env*` to .gitignore |
| 14. Event System & DDD | PASS | Fully aligned with DDD_RULES.md |
| 15. Sync & Network | FAIL | No soft-delete propagation; no retry/error interceptors |

**Pass: 4 | Partial Fail: 4 | Fail: 7**

---

## CRITICAL — Fix Immediately

### BUG: Missing `.toLocal()` in voidInvoice hash computation
- **File:** `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart:260`
- **Impact:** Voiding an invoice issued between midnight and 2 AM CET/CEST produces a wrong hash. The anulacion hash uses UTC date (from Drift) instead of local date, causing a date boundary mismatch. This makes the hash **legally non-compliant** with Orden HAC/1177/2024.
- **Fix:** Change `issuedAt: invoice.issuedAt` to `issuedAt: invoice.issuedAt.toLocal()`

---

## HIGH Priority

### H1. Generated files tracked in git (34 files)
- **Issue:** `.gitignore` does not contain `*.freezed.dart`, `*.g.dart`, or `*.drift.dart` patterns, contradicting CLAUDE.md.
- **Fix:** Add patterns to `.gitignore` and run `git rm --cached` for the 34 affected files.

### H2. Design system adoption is near-zero
- `MollarButton` has **0 usages** across all features — it is dead code.
- `MollarSearchBar` has **0 usages**.
- ~40+ instances of raw `ElevatedButton`, `FilledButton`, `OutlinedButton` across all features.
- Raw `TextField` used in 6 places where `MollarTextField` exists.
- ~25 instances of hardcoded `Colors.*` constants; ~16 hardcoded hex `Color(0xFF...)` values.
- **Only `business_settings_page` and the catalog category form** use design system components consistently.

### H3. Sync layer has no soft-delete propagation
- `DeltaBuilder` and `MergeStrategy` in `libraries/mollar_sync/` have no tombstone/`deletedAt` handling.
- Hard-deleted rows will reappear on other devices after the next pull sync.

### H4. Network layer missing error handling
- `MollarDio` has no retry interceptor and no `DioException` → `Failure` mapping interceptor.
- Production AEAT QR URL (`environment_config.dart:57`) points to `prewww2.aeat.es` (pre-production sandbox), not production.

### H5. `failed_submissions_page.dart` and `device_management_page.dart` are entirely unlocalised
- `failed_submissions_page.dart`: 9 hardcoded English strings
- `device_management_page.dart`: 11 hardcoded Spanish strings
- `invoice_detail_content.dart:118`: exposes raw enum names (`ISSUED`, `PAID`, `ANNULLED`) to users

---

## MEDIUM Priority

### M1. Barrel files over-export (4/5 features)
Barrel files export pages, widgets, and data services beyond the allowed set (DI, routes, Drift tables, BLoCs):
- `feature_client`: exports `ClientListPage`, `ClientPickerPage`
- `feature_invoice`: exports `PaymentBottomSheet`, `SyncStatusIndicator`, `AeatCertificateService`, `SubmissionQueueManager`
- `feature_settings`: exports `BusinessSettingsPage`, `DeviceManagementPage`, `SettingsHubPage`
- `feature_pos`: exports `PosPage`, `AdhocItemSheet`, `ComplementSelectionSheet`
- Only `feature_catalog` passes.

### M2. State management pattern violations
- `payment_state.dart` and `cart_state.dart` use `@freezed` sealed class instead of single `Equatable` data class + `Status` enum.
- `sync_status_bloc.dart:57`: `_onRetry` discards the `Either` result from `_retrySubmission` — no error feedback to user.
- `product_bloc.dart:59-83`: mixes `isLeft()`/`getOrElse` with `fold()` pattern.

### M3. Client & Settings routes defined in app_router
- `app/lib/src/router/app_router.dart:120-143`: Client routes should be in `feature_client`.
- `app/lib/src/router/app_router.dart:146-203`: Settings routes should be in `feature_settings`.
- Catalog and Invoice features follow the correct pattern (spread from feature routes).

### M4. `mollar_sync` imports `mollar_core` (violates library dependency rule)
- 4 files in `libraries/mollar_sync/lib/src/` import `package:mollar_core/mollar_core.dart`.

### M5. `VerifyHashChainUseCase` doesn't extend `UseCase` base class
- `core/mollar_invoice_domain/lib/src/usecases/verify_hash_chain_use_case.dart:36`
- Misses automatic logging and standardized `call()` invocation.

### M6. DI violations
- `CartBloc` at `pos_injection.dart:9` registered as `registerLazySingleton` (should be factory per convention).
- `PaymentBloc` constructed directly at `payment_bottom_sheet.dart:58`, not registered in DI at all.

---

## LOW Priority

### L1. Test coverage gaps
**Packages with 0 tests:**
- `core/mollar_device_domain/` — no test directory exists
- `core/mollar_l10n/` — no test directory exists
- `libraries/mollar_network/` — no test directory exists

**Repository implementations without tests (6):**
- `client_repository_impl.dart`
- `business_config_repository_impl.dart`
- `complement_repository_impl.dart`
- `invoice_repository_impl.dart`
- `submission_repository_impl.dart`
- `invoice_hash_repository_impl.dart`

**Other test gaps:**
- `ClientFormCubit` has no test file.

### L2. Unused imports in production code
- `app/lib/src/di/injection.dart:19` — unused import of `event_deserializer_registry.dart`
- `core/mollar_event_store/lib/src/drift_event_store.dart:8` — unused import of `domain_events_table.dart`

### L3. Hardcoded strings in client feature
- `client_form_dialog.dart:151` — `'Correo electronico'`
- `client_form_dialog.dart:166` — `'Telefono'`

### L4. Minor sync issues
- `hub_elector.dart:47-52`: `advertiseHub()` is a no-op stub (only logs, doesn't register mDNS).
- `sync_engine.dart:96,106`: `_readAllTables()` called redundantly twice per cycle.
- `sync_server.dart:83-102`: Pull endpoint has no authentication.

### L5. Add `.env*` to .gitignore
- `.env.pre` exists untracked; no `.env*` pattern in `.gitignore` to prevent accidental commits.

---

## What's Clean (PASS highlights)

- **Value Objects** — All 10 VOs use private constructors + `create()` factory returning `Either`. FormzInputs delegate 100% to domain VOs.
- **Event System** — All 16 domain events across 4 bounded contexts fully implemented. 3-layer architecture (DomainEvent → EventStore → EventBus) is clean. Outbox pattern with crash recovery works.
- **Error Handling** — All 8 repository implementations consistently wrap in `Either<Failure, T>`. Failure sealed class used correctly everywhere.
- **Equatable props** — All 9 state classes have complete `props` lists. No missing fields.
- **Environment security** — No secrets in source code. Dev tools properly gated behind `AppEnvironment.dev`. AEAT cert password injected via `--dart-define`.
- **Hash chain (mostly)** — SHA-256 computation, field names, monetary formatting, date formatting, per-series scoping, and chain verification are all correct. Only the `.toLocal()` bug in void path needs fixing.
- **Freezed events** — All 10 event files correctly use `@freezed`.
- **No `print()` in production** — Logger used correctly everywhere.
- **`const` constructors** — Design system widgets all use `const` + modern `super.key`.
