# Architecture Repair Design

> **Date:** 2026-04-08
> **Branch:** `feat/mvp-polish-empty-states-confirmations-snackbars`
> **Scope:** Fix 4 architecture violations identified in `docs/FULL_CODE_REVIEW_REPORT.md`
> **Approach:** Clean Architecture + SOLID + DDD pattern compliance

---

## Context

A full code review (2026-04-08) found 8 failing sections. Investigation revealed 3 high-priority issues were already fixed (CartBloc singleton, MollarDio interceptors, summary card hardcoded strings). This spec addresses the 4 remaining architecture violations.

---

## Fix A: CartState & PaymentState — Freezed to Equatable+Status

### Problem
`CartState` and `PaymentState` use `@freezed` with boolean flags instead of the project-standard Equatable + Status enum pattern. This creates inconsistency across 11 BLoC states (9 follow the pattern, 2 don't).

### Design

**CartState migration:**

- New enum: `CartStatus { initial, loading, success, failure }`
- Replace `@freezed abstract class CartState with _$CartState` with `class CartState extends Equatable`
- Remove `part 'cart_state.freezed.dart'`
- Replace `bool isProcessing` with `CartStatus status` field
- Add `Failure? failure` field for error reporting alongside existing `String? checkoutError`
- Add convenience getter: `bool get isLoading => status == CartStatus.loading`
- Write manual `copyWith()` using nullable `Function()` pattern for nullable fields (`checkoutError`, `checkoutInvoiceId`, `pendingClientId`, `failure`)
- All computed getters remain unchanged: `items`, `pendingOrderIds`, `subtotal`, `total`, `totalTax`, `taxBreakdown`, `isEmpty`, `totalItems`

**PaymentState migration:**

- New enum: `PaymentStatus { initial, confirmed }`
- Same structural migration as CartState
- `PaymentStatus` is minimal because this is a synchronous numpad state machine — no loading/failure states needed
- Replace `List<PaymentEntry>? confirmedEntries` navigation flag with `PaymentStatus status` (confirmed entries still stored)
- All computed getters remain unchanged: `currentAmount`, `totalPaid`, `remaining`, `canConfirmCash`, `cashChange`, `canConfirmSplit`, `splitChange`

**BLoC updates:**

- `cart_bloc.dart`: Replace `isProcessing: true/false` with `status: CartStatus.loading/success/failure`
- `payment_bloc.dart`: Minimal changes — replace `confirmedEntries` null-check pattern with `status: PaymentStatus.confirmed`

**Test updates:**

- `cart_bloc_test.dart`: Update `_stateWith()` helper and state matchers to use plain constructor + `copyWith()`
- `payment_bloc_test.dart`: Same pattern — update state construction, same assertions

### Files Changed
- `features/feature_pos/lib/src/presentation/bloc/cart_state.dart`
- `features/feature_pos/lib/src/presentation/bloc/cart_bloc.dart`
- `features/feature_pos/test/presentation/bloc/cart_bloc_test.dart`
- `features/feature_invoice/lib/src/presentation/bloc/payment_state.dart`
- `features/feature_invoice/lib/src/presentation/bloc/payment_bloc.dart`
- `features/feature_invoice/test/presentation/bloc/payment_bloc_test.dart`
- `features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart` (if state access patterns change)

---

## Fix B: PaymentBloc into DI

### Problem
`PaymentBloc` is directly instantiated in `payment_bottom_sheet.dart:58` with `PaymentBloc(total: total)`. It's the only BLoC not registered in get_it, breaking DI consistency.

### Design

**Registration** in `features/feature_invoice/lib/src/di/invoice_injection.dart`:
```dart
sl.registerFactoryParam<PaymentBloc, double, void>(
  (total, _) => PaymentBloc(total: total),
);
```

**Usage** in `payment_bottom_sheet.dart`:
```dart
create: (_) => GetIt.instance<PaymentBloc>(param1: total),
```

Uses `registerFactoryParam` — idiomatic get_it for runtime-parameterized factories. Each bottom sheet opening gets a fresh instance (factory lifecycle).

### Files Changed
- `features/feature_invoice/lib/src/di/invoice_injection.dart`
- `features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart`

---

## Fix C: VerifyHashChainUseCase — Split into Two Use Cases

### Problem
`VerifyHashChainUseCase` is a plain class with two public methods (`verify` and `verifyAll`) instead of extending the `UseCase<Output, Params>` base class. It's the only use case (out of 22) that doesn't follow the convention, missing automatic logging.

### Design

**Split into two use cases following SRP:**

1. `VerifyHashChainUseCase extends UseCase<ChainVerificationResult, String>`
   - `execute(String seriesPrefix)` — verifies a single series
   - Injects `InvoiceHashRepository` and `InvoiceHashService`
   - Contains the core verification logic (sequence continuity, hash chain integrity, hash recomputation)

2. `VerifyAllHashChainsUseCase extends UseCase<List<ChainVerificationResult>, NoParams>`
   - `execute(NoParams params)` — verifies all series
   - Injects `InvoiceHashRepository` (to get all series prefixes) and `VerifyHashChainUseCase` (composition, not duplication)
   - Iterates series, calls single-series use case, aggregates results

**DI registration:**
```dart
sl.registerFactory(() => VerifyHashChainUseCase(
  hashRepository: sl(), hashService: sl(),
));
sl.registerFactory(() => VerifyAllHashChainsUseCase(
  hashRepository: sl(), verifyHashChain: sl(),
));
```

**Test split:** Existing test file splits into two files mirroring the new structure. Same assertions, reorganized by use case.

### Files Changed
- `core/mollar_invoice_domain/lib/src/usecases/verify_hash_chain_use_case.dart` (refactor)
- `core/mollar_invoice_domain/lib/src/usecases/verify_all_hash_chains_use_case.dart` (new)
- `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart` (barrel export)
- `core/mollar_invoice_domain/test/usecases/verify_hash_chain_use_case_test.dart` (update)
- `core/mollar_invoice_domain/test/usecases/verify_all_hash_chains_use_case_test.dart` (new)
- DI registration file for invoice domain (if one exists, otherwise app-level)

---

## Fix D: Reclassify mollar_sync to core/

### Problem
`libraries/mollar_sync` imports `mollar_core` and `mollar_device_domain`, violating the rule `libraries/* -> external deps only`.

### Design

Mechanical directory move:
1. Move `libraries/mollar_sync/` to `core/mollar_sync/`
2. Update `core/mollar_sync/pubspec.yaml`: change dependency paths from `../../core/X` to `../X`
3. Update `app/pubspec.yaml`: change mollar_sync path from `../libraries/mollar_sync` to `../core/mollar_sync`
4. No `melos.yaml` changes needed — `core/**` glob auto-discovers

**Validation:** `melos bootstrap` + `melos run analyze` must pass.

### Files Changed
- `libraries/mollar_sync/` directory (moved to `core/mollar_sync/`)
- `core/mollar_sync/pubspec.yaml` (path updates)
- `app/pubspec.yaml` (path update)

---

## Implementation Order

1. **Fix D** (mollar_sync reclassification) — mechanical, zero risk, unblocks clean analyze
2. **Fix C** (VerifyHashChainUseCase split) — isolated domain change, no UI impact
3. **Fix B** (PaymentBloc DI) — small scope, 2 files
4. **Fix A** (State migrations) — largest change, most test updates, done last to minimize rebase conflicts

## Validation Strategy

After each fix:
- `melos run analyze` — zero warnings
- `melos run test` — all tests pass
- Targeted test run for affected package

After all fixes:
- `melos run prepare` — full clean build
- Code review agent validates Clean/SOLID/DDD/BLoC patterns
