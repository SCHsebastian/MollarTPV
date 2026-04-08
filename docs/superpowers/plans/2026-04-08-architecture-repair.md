# Architecture Repair Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix 4 architecture violations identified in the code review: package reclassification, use case contract, DI registration, and state pattern migration.

**Architecture:** Clean Architecture + DDD with flutter_bloc state management. Monorepo with strict dependency rules: `libraries/* → external deps only`, `core/* → libraries/*`, `features/* → core/*, libraries/*`, `app → all`.

**Tech Stack:** Flutter 3.41.2, Dart 3.11, Melos, flutter_bloc, freezed, equatable, fpdart, get_it, drift, bloc_test, mocktail

---

### Task 1: Reclassify mollar_sync from libraries/ to core/

`mollar_sync` imports `mollar_core` and `mollar_device_domain`, violating `libraries/* → external deps only`. Moving it to `core/` fixes the dependency rule.

**Files:**
- Move: `libraries/mollar_sync/` → `core/mollar_sync/`
- Modify: `core/mollar_sync/pubspec.yaml` (path updates)

- [ ] **Step 1: Move the directory**

```bash
mv libraries/mollar_sync core/mollar_sync
```

- [ ] **Step 2: Update dependency paths in core/mollar_sync/pubspec.yaml**

Replace the two core dependency paths from `../../core/` to `../`:

In `core/mollar_sync/pubspec.yaml`, change:

```yaml
  mollar_core:
    path: ../../core/mollar_core
  mollar_device_domain:
    path: ../../core/mollar_device_domain
```

to:

```yaml
  mollar_core:
    path: ../mollar_core
  mollar_device_domain:
    path: ../mollar_device_domain
```

- [ ] **Step 3: Run melos bootstrap and verify**

```bash
melos bootstrap
```

Expected: All packages resolve successfully. The workspace root `pubspec.yaml` already globs `core/*` so mollar_sync is auto-discovered.

- [ ] **Step 4: Run static analysis**

```bash
melos run analyze
```

Expected: Zero errors. All imports use `package:mollar_sync/` which resolves by name, not path.

- [ ] **Step 5: Commit**

```bash
git add -A
git commit -m "refactor: reclassify mollar_sync from libraries/ to core/

mollar_sync imports mollar_core and mollar_device_domain, violating
the libraries/* → external deps only rule. Moving to core/ fixes this."
```

---

### Task 2: Split VerifyHashChainUseCase into two UseCase-compliant classes

The current `VerifyHashChainUseCase` is a plain class with `verify()` and `verifyAll()` methods. It should extend `UseCase<Output, Params>` for auto-logging and architectural consistency. Since UseCase has a single `call()` contract, we split into two use cases.

**Files:**
- Modify: `core/mollar_invoice_domain/lib/src/usecases/verify_hash_chain_use_case.dart`
- Create: `core/mollar_invoice_domain/lib/src/usecases/verify_all_hash_chains_use_case.dart`
- Modify: `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart` (barrel export)
- Modify: `core/mollar_invoice_domain/test/usecases/verify_hash_chain_use_case_test.dart`
- Create: `core/mollar_invoice_domain/test/usecases/verify_all_hash_chains_use_case_test.dart`
- Modify: `features/feature_invoice/lib/src/di/invoice_injection.dart`
- Modify: `app/lib/src/services/startup_chain_verifier.dart`
- Modify: `app/lib/src/di/injection.dart`

- [ ] **Step 1: Write the failing test for single-series VerifyHashChainUseCase**

Replace `core/mollar_invoice_domain/test/usecases/verify_hash_chain_use_case_test.dart` with the updated version that calls the use case via `call()` (the UseCase contract) instead of `.verify()`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockInvoiceHashRepository extends Mock
    implements InvoiceHashRepository {}

void main() {
  late MockInvoiceHashRepository mockRepo;
  late VerifyHashChainUseCase useCase;
  const hashService = InvoiceHashService();

  setUp(() {
    mockRepo = MockInvoiceHashRepository();
    useCase = VerifyHashChainUseCase(
      hashRepository: mockRepo,
      hashService: hashService,
    );
  });

  HashChainLink link({
    required int seq,
    required String hash,
    String? previousHash,
    String nif = '12345678Z',
    String prefix = 'A',
    double totalTax = 4.34,
    double totalAmount = 25.00,
    String generatedAt = '2027-01-15T19:20:30+01:00',
    HashRecordType recordType = HashRecordType.alta,
  }) {
    return HashChainLink(
      invoiceId: 'inv-$seq',
      seriesPrefix: InvoiceSeries.fromTrusted(prefix),
      sequenceNumber: seq,
      nif: nif,
      issuedAt: DateTime(2027, 1, 15),
      invoiceType: InvoiceType.f2,
      totalTax: Money.fromTrusted(totalTax),
      totalAmount: Money.fromTrusted(totalAmount),
      generatedAt: generatedAt,
      storedHash: hash,
      recordType: recordType,
      storedPreviousHash: previousHash,
    );
  }

  setUpAll(() {
    registerFallbackValue(InvoiceSeries.fromTrusted('A'));
  });

  group('VerifyHashChainUseCase (call)', () {
    test('returns valid for empty chain', () async {
      when(() => mockRepo.getChainForVerification(any()))
          .thenAnswer((_) async => const Right([]));

      final result = await useCase(InvoiceSeries.fromTrusted('A'));

      expect(result.isRight(), true);
      result.fold((_) {}, (verification) {
        expect(verification.isValid, true);
        expect(verification.brokenLinks, isEmpty);
      });
    });

    test('returns valid for a correct single-invoice chain', () async {
      final hash = hashService.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(4.34),
        totalAmount: Money.fromTrusted(25.00),
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );

      when(() => mockRepo.getChainForVerification(any()))
          .thenAnswer((_) async => Right([
                link(seq: 1, hash: hash.value),
              ]));

      final result = await useCase(InvoiceSeries.fromTrusted('A'));

      expect(result.isRight(), true);
      result.fold((_) {}, (v) => expect(v.isValid, true));
    });

    test('returns valid for a correct multi-invoice chain', () async {
      final hash1 = hashService.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(4.34),
        totalAmount: Money.fromTrusted(25.00),
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );
      final hash2 = hashService.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(10.00),
        totalAmount: Money.fromTrusted(50.00),
        previousHash: hash1.value,
        generatedAt: '2027-01-15T20:00:00+01:00',
      );

      when(() => mockRepo.getChainForVerification(any()))
          .thenAnswer((_) async => Right([
                link(seq: 1, hash: hash1.value),
                link(
                  seq: 2,
                  hash: hash2.value,
                  previousHash: hash1.value,
                  totalTax: 10.00,
                  totalAmount: 50.00,
                  generatedAt: '2027-01-15T20:00:00+01:00',
                ),
              ]));

      final result = await useCase(InvoiceSeries.fromTrusted('A'));
      result.fold((_) {}, (v) => expect(v.isValid, true));
    });

    test('detects tampered hash', () async {
      when(() => mockRepo.getChainForVerification(any()))
          .thenAnswer((_) async => Right([
                link(
                  seq: 1,
                  hash: 'tampered_hash_value_that_is_wrong',
                ),
              ]));

      final result = await useCase(InvoiceSeries.fromTrusted('A'));
      result.fold((_) {}, (v) {
        expect(v.isValid, false);
        expect(v.brokenLinks.length, 1);
        expect(v.brokenLinks.first.sequenceNumber, 1);
      });
    });

    test('detects sequence number gap', () async {
      final hash1 = hashService.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(4.34),
        totalAmount: Money.fromTrusted(25.00),
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );
      final hash3 = hashService.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(10.00),
        totalAmount: Money.fromTrusted(50.00),
        previousHash: hash1.value,
        generatedAt: '2027-01-15T20:00:00+01:00',
      );

      when(() => mockRepo.getChainForVerification(any()))
          .thenAnswer((_) async => Right([
                link(seq: 1, hash: hash1.value),
                link(
                  seq: 3,
                  hash: hash3.value,
                  previousHash: hash1.value,
                  totalTax: 10.00,
                  totalAmount: 50.00,
                  generatedAt: '2027-01-15T20:00:00+01:00',
                ),
              ]));

      final result = await useCase(InvoiceSeries.fromTrusted('A'));
      result.fold((_) {}, (v) {
        expect(v.isValid, false);
        expect(
          v.brokenLinks.any((b) => b.reason.contains('Sequence gap')),
          true,
        );
      });
    });

    test('validates anulacion record in chain', () async {
      final altaHash = hashService.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(4.34),
        totalAmount: Money.fromTrusted(25.00),
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );
      final anulacionHash = hashService.computeAnulacionHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        previousHash: altaHash.value,
        generatedAt: '2027-01-16T10:00:00+01:00',
      );

      when(() => mockRepo.getChainForVerification(any()))
          .thenAnswer((_) async => Right([
                link(seq: 1, hash: altaHash.value),
                link(
                  seq: 2,
                  hash: anulacionHash.value,
                  previousHash: altaHash.value,
                  recordType: HashRecordType.anulacion,
                  generatedAt: '2027-01-16T10:00:00+01:00',
                ),
              ]));

      final result = await useCase(InvoiceSeries.fromTrusted('A'));
      result.fold((_) {}, (v) => expect(v.isValid, true));
    });

    test('detects break in chain continuity', () async {
      final hash1 = hashService.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(4.34),
        totalAmount: Money.fromTrusted(25.00),
        previousHash: '',
        generatedAt: '2027-01-15T19:20:30+01:00',
      );
      final wrongPrevious = 'aaaa' * 16;
      final hash2WithWrongChain = hashService.computeAltaHash(
        nif: '12345678Z',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        issuedAt: DateTime(2027, 1, 15),
        invoiceType: InvoiceType.f2,
        totalTax: Money.fromTrusted(10.00),
        totalAmount: Money.fromTrusted(50.00),
        previousHash: wrongPrevious,
        generatedAt: '2027-01-15T20:00:00+01:00',
      );

      when(() => mockRepo.getChainForVerification(any()))
          .thenAnswer((_) async => Right([
                link(seq: 1, hash: hash1.value),
                link(
                  seq: 2,
                  hash: hash2WithWrongChain.value,
                  previousHash: wrongPrevious,
                  totalTax: 10.00,
                  totalAmount: 50.00,
                  generatedAt: '2027-01-15T20:00:00+01:00',
                ),
              ]));

      final result = await useCase(InvoiceSeries.fromTrusted('A'));
      result.fold((_) {}, (v) {
        expect(v.isValid, false);
        expect(v.brokenLinks.length, 1);
        expect(v.brokenLinks.first.sequenceNumber, 2);
      });
    });
  });
}
```

- [ ] **Step 2: Run the test to verify it fails**

```bash
cd core/mollar_invoice_domain && flutter test test/usecases/verify_hash_chain_use_case_test.dart -v
```

Expected: FAIL — `VerifyHashChainUseCase` doesn't extend `UseCase`, so `useCase(params)` (the `call()` method) won't compile.

- [ ] **Step 3: Implement VerifyHashChainUseCase extending UseCase**

Replace `core/mollar_invoice_domain/lib/src/usecases/verify_hash_chain_use_case.dart` with:

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_hash_repository.dart';
import 'package:mollar_invoice_domain/src/services/invoice_hash_service.dart';

/// Result of verifying a hash chain for a single series.
class ChainVerificationResult {
  const ChainVerificationResult({
    required this.seriesPrefix,
    required this.totalLinks,
    required this.brokenLinks,
  });

  final InvoiceSeries seriesPrefix;
  final int totalLinks;
  final List<BrokenLink> brokenLinks;

  bool get isValid => brokenLinks.isEmpty;
}

/// Describes a single broken link in the hash chain.
class BrokenLink {
  const BrokenLink({
    required this.invoiceId,
    required this.sequenceNumber,
    required this.reason,
  });

  final String invoiceId;
  final int sequenceNumber;
  final String reason;
}

/// Walks the hash chain for a single series, recomputes each hash,
/// and confirms integrity.
class VerifyHashChainUseCase
    extends UseCase<ChainVerificationResult, InvoiceSeries> {
  const VerifyHashChainUseCase({
    required InvoiceHashRepository hashRepository,
    required InvoiceHashService hashService,
  })  : _hashRepository = hashRepository,
        _hashService = hashService;

  final InvoiceHashRepository _hashRepository;
  final InvoiceHashService _hashService;

  @override
  Future<Either<Failure, ChainVerificationResult>> execute(
    InvoiceSeries seriesPrefix,
  ) async {
    final chainResult =
        await _hashRepository.getChainForVerification(seriesPrefix);

    return chainResult.fold(
      Left.new,
      (chain) {
        final brokenLinks = <BrokenLink>[];
        String? expectedPreviousHash;
        int? previousSeqNumber;

        for (final link in chain) {
          // 1. Check sequence number continuity (detect gaps).
          final expectedSeq = (previousSeqNumber ?? 0) + 1;
          if (link.sequenceNumber != expectedSeq) {
            brokenLinks.add(BrokenLink(
              invoiceId: link.invoiceId,
              sequenceNumber: link.sequenceNumber,
              reason: 'Sequence gap: expected $expectedSeq, '
                  'found ${link.sequenceNumber}',
            ));
          }

          // 2. Check previousHash continuity.
          if (link.storedPreviousHash != expectedPreviousHash) {
            brokenLinks.add(BrokenLink(
              invoiceId: link.invoiceId,
              sequenceNumber: link.sequenceNumber,
              reason: 'Previous hash mismatch: '
                  'stored="${link.storedPreviousHash}", '
                  'expected="$expectedPreviousHash"',
            ));
          }

          // 3. Recompute hash and compare (formula depends on record type).
          final recomputed = switch (link.recordType) {
            HashRecordType.anulacion => _hashService.computeAnulacionHash(
                nif: link.nif,
                seriesPrefix: link.seriesPrefix,
                issuedAt: link.issuedAt,
                previousHash: link.storedPreviousHash ?? '',
                generatedAt: link.generatedAt,
              ),
            HashRecordType.alta => _hashService.computeAltaHash(
                nif: link.nif,
                seriesPrefix: link.seriesPrefix,
                issuedAt: link.issuedAt,
                invoiceType: link.invoiceType,
                totalTax: link.totalTax,
                totalAmount: link.totalAmount,
                previousHash: link.storedPreviousHash ?? '',
                generatedAt: link.generatedAt,
              ),
          };

          if (recomputed.value != link.storedHash) {
            brokenLinks.add(BrokenLink(
              invoiceId: link.invoiceId,
              sequenceNumber: link.sequenceNumber,
              reason: 'Hash mismatch: stored="${link.storedHash}", '
                  'recomputed="${recomputed.value}"',
            ));
          }

          expectedPreviousHash = link.storedHash;
          previousSeqNumber = link.sequenceNumber;
        }

        return Right(ChainVerificationResult(
          seriesPrefix: seriesPrefix,
          totalLinks: chain.length,
          brokenLinks: brokenLinks,
        ));
      },
    );
  }
}
```

- [ ] **Step 4: Run the test to verify it passes**

```bash
cd core/mollar_invoice_domain && flutter test test/usecases/verify_hash_chain_use_case_test.dart -v
```

Expected: ALL PASS

- [ ] **Step 5: Write the failing test for VerifyAllHashChainsUseCase**

Create `core/mollar_invoice_domain/test/usecases/verify_all_hash_chains_use_case_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockInvoiceHashRepository extends Mock
    implements InvoiceHashRepository {}

class MockVerifyHashChainUseCase extends Mock
    implements VerifyHashChainUseCase {}

void main() {
  late MockInvoiceHashRepository mockRepo;
  late MockVerifyHashChainUseCase mockVerifySingle;
  late VerifyAllHashChainsUseCase useCase;

  setUp(() {
    mockRepo = MockInvoiceHashRepository();
    mockVerifySingle = MockVerifyHashChainUseCase();
    useCase = VerifyAllHashChainsUseCase(
      hashRepository: mockRepo,
      verifyHashChain: mockVerifySingle,
    );
  });

  setUpAll(() {
    registerFallbackValue(InvoiceSeries.fromTrusted('A'));
    registerFallbackValue(const NoParams());
  });

  group('VerifyAllHashChainsUseCase', () {
    test('returns empty list when no series exist', () async {
      when(() => mockRepo.getAllSeriesPrefixes())
          .thenAnswer((_) async => const Right([]));

      final result = await useCase(const NoParams());

      expect(result.isRight(), true);
      result.fold((_) {}, (results) {
        expect(results, isEmpty);
      });
    });

    test('verifies each series independently', () async {
      final seriesA = InvoiceSeries.fromTrusted('A');
      final seriesB = InvoiceSeries.fromTrusted('B');

      when(() => mockRepo.getAllSeriesPrefixes())
          .thenAnswer((_) async => Right([seriesA, seriesB]));

      when(() => mockVerifySingle(seriesA)).thenAnswer(
        (_) async => Right(ChainVerificationResult(
          seriesPrefix: seriesA,
          totalLinks: 5,
          brokenLinks: const [],
        )),
      );
      when(() => mockVerifySingle(seriesB)).thenAnswer(
        (_) async => Right(ChainVerificationResult(
          seriesPrefix: seriesB,
          totalLinks: 3,
          brokenLinks: const [],
        )),
      );

      final result = await useCase(const NoParams());

      result.fold((_) {}, (results) {
        expect(results.length, 2);
        expect(results[0].isValid, true);
        expect(results[1].isValid, true);
      });
    });

    test('propagates failure as broken chain when single series fails',
        () async {
      final seriesA = InvoiceSeries.fromTrusted('A');

      when(() => mockRepo.getAllSeriesPrefixes())
          .thenAnswer((_) async => Right([seriesA]));
      when(() => mockVerifySingle(seriesA)).thenAnswer(
        (_) async => const Left(CacheFailure('DB connection lost')),
      );

      final result = await useCase(const NoParams());

      result.fold((_) {}, (results) {
        expect(results.length, 1);
        expect(results.first.isValid, false);
        expect(
          results.first.brokenLinks.first.reason,
          contains('DB connection lost'),
        );
      });
    });

    test('returns Left when getAllSeriesPrefixes fails', () async {
      when(() => mockRepo.getAllSeriesPrefixes())
          .thenAnswer((_) async => const Left(CacheFailure('DB error')));

      final result = await useCase(const NoParams());

      expect(result.isLeft(), true);
    });
  });
}
```

- [ ] **Step 6: Run the test to verify it fails**

```bash
cd core/mollar_invoice_domain && flutter test test/usecases/verify_all_hash_chains_use_case_test.dart -v
```

Expected: FAIL — `VerifyAllHashChainsUseCase` doesn't exist yet.

- [ ] **Step 7: Implement VerifyAllHashChainsUseCase**

Create `core/mollar_invoice_domain/lib/src/usecases/verify_all_hash_chains_use_case.dart`:

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/src/repositories/invoice_hash_repository.dart';
import 'package:mollar_invoice_domain/src/usecases/verify_hash_chain_use_case.dart';

/// Verifies all hash chains across all invoice series.
///
/// Delegates per-series verification to [VerifyHashChainUseCase].
/// If a single series fails to load, it is reported as a broken chain
/// rather than failing the entire operation.
class VerifyAllHashChainsUseCase
    extends UseCase<List<ChainVerificationResult>, NoParams> {
  const VerifyAllHashChainsUseCase({
    required InvoiceHashRepository hashRepository,
    required VerifyHashChainUseCase verifyHashChain,
  })  : _hashRepository = hashRepository,
        _verifyHashChain = verifyHashChain;

  final InvoiceHashRepository _hashRepository;
  final VerifyHashChainUseCase _verifyHashChain;

  @override
  Future<Either<Failure, List<ChainVerificationResult>>> execute(
    NoParams params,
  ) async {
    final prefixesResult = await _hashRepository.getAllSeriesPrefixes();

    return prefixesResult.fold(
      Left.new,
      (prefixes) async {
        final results = <ChainVerificationResult>[];
        for (final prefix in prefixes) {
          final result = await _verifyHashChain(prefix);
          final verification = result.fold(
            (failure) => ChainVerificationResult(
              seriesPrefix: prefix,
              totalLinks: 0,
              brokenLinks: [
                BrokenLink(
                  invoiceId: '',
                  sequenceNumber: 0,
                  reason: 'Failed to load chain: ${failure.message}',
                ),
              ],
            ),
            (v) => v,
          );
          results.add(verification);
        }
        return Right(results);
      },
    );
  }
}
```

- [ ] **Step 8: Add barrel export**

In `core/mollar_invoice_domain/lib/mollar_invoice_domain.dart`, add after line 25 (`verify_hash_chain_use_case.dart` export):

```dart
export 'src/usecases/verify_all_hash_chains_use_case.dart';
```

- [ ] **Step 9: Run both use case tests**

```bash
cd core/mollar_invoice_domain && flutter test test/usecases/ -v
```

Expected: ALL PASS

- [ ] **Step 10: Update DI registration in invoice_injection.dart**

In `features/feature_invoice/lib/src/di/invoice_injection.dart`, replace lines 78-81:

```dart
    ..registerLazySingleton(() => VerifyHashChainUseCase(
          hashRepository: sl(),
          hashService: sl(),
        ))
```

with:

```dart
    ..registerLazySingleton(() => VerifyHashChainUseCase(
          hashRepository: sl(),
          hashService: sl(),
        ))
    ..registerLazySingleton(() => VerifyAllHashChainsUseCase(
          hashRepository: sl(),
          verifyHashChain: sl(),
        ))
```

- [ ] **Step 11: Update StartupChainVerifier to use VerifyAllHashChainsUseCase**

Replace `app/lib/src/services/startup_chain_verifier.dart` with:

```dart
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// Runs hash chain verification on app startup.
///
/// Non-blocking — returns broken chain results (if any).
/// If verification fails to run, returns an empty list
/// to avoid blocking the user.
class StartupChainVerifier {
  const StartupChainVerifier({
    required VerifyAllHashChainsUseCase verifyAllHashChains,
  }) : _verifyAllHashChains = verifyAllHashChains;

  final VerifyAllHashChainsUseCase _verifyAllHashChains;

  /// Runs verification and returns only broken chains.
  Future<List<ChainVerificationResult>> verify() async {
    final result = await _verifyAllHashChains(const NoParams());
    return result.fold(
      (_) => [],
      (results) => results.where((r) => !r.isValid).toList(),
    );
  }
}
```

- [ ] **Step 12: Update app DI to use VerifyAllHashChainsUseCase**

In `app/lib/src/di/injection.dart`, replace lines 89-92:

```dart
    ..registerLazySingleton(
      () => StartupChainVerifier(
        verifyHashChain: sl<VerifyHashChainUseCase>(),
      ),
    );
```

with:

```dart
    ..registerLazySingleton(
      () => StartupChainVerifier(
        verifyAllHashChains: sl<VerifyAllHashChainsUseCase>(),
      ),
    );
```

- [ ] **Step 13: Update integration test to use call() instead of .verify()**

In `features/feature_invoice/test/integration/sp5_integration_test.dart`, the old `.verify()` method no longer exists — it's now `call()` (invoked as `useCase(params)`).

Replace all three occurrences:

Line 282:
```dart
// Before:
await verifyHashChainUseCase.verify(invoice.seriesPrefix);
// After:
await verifyHashChainUseCase(invoice.seriesPrefix);
```

Line 388:
```dart
// Before:
final chainResult = await verifyHashChainUseCase.verify(
// After:
final chainResult = await verifyHashChainUseCase(
```

Line 456:
```dart
// Before:
final chainResult = await verifyHashChainUseCase.verify(
// After:
final chainResult = await verifyHashChainUseCase(
```

- [ ] **Step 14: Run full analysis and tests**

```bash
melos run analyze && cd core/mollar_invoice_domain && flutter test -v
```

Expected: Zero errors, all tests pass.

- [ ] **Step 14: Commit**

```bash
git add core/mollar_invoice_domain/lib/src/usecases/verify_hash_chain_use_case.dart \
  core/mollar_invoice_domain/lib/src/usecases/verify_all_hash_chains_use_case.dart \
  core/mollar_invoice_domain/lib/mollar_invoice_domain.dart \
  core/mollar_invoice_domain/test/usecases/ \
  features/feature_invoice/lib/src/di/invoice_injection.dart \
  features/feature_invoice/test/integration/sp5_integration_test.dart \
  app/lib/src/services/startup_chain_verifier.dart \
  app/lib/src/di/injection.dart
git commit -m "refactor: split VerifyHashChainUseCase into two UseCase-compliant classes

VerifyHashChainUseCase now extends UseCase<ChainVerificationResult, InvoiceSeries>
for single-series verification. New VerifyAllHashChainsUseCase extends
UseCase<List<ChainVerificationResult>, NoParams> for all-series verification.
Both gain automatic logging from the UseCase base class."
```

---

### Task 3: Register PaymentBloc in DI with registerFactoryParam

`PaymentBloc` is the only BLoC directly instantiated in a widget. It takes a runtime parameter (`total`), which `registerFactoryParam` handles.

**Files:**
- Modify: `features/feature_invoice/lib/src/di/invoice_injection.dart`
- Modify: `features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart`

- [ ] **Step 1: Add PaymentBloc import and registration in invoice_injection.dart**

At the top of `features/feature_invoice/lib/src/di/invoice_injection.dart`, add the import (after line 14, the sync_status_bloc import):

```dart
import 'package:feature_invoice/src/presentation/bloc/payment_bloc.dart';
```

Then in the BLoC registration section (after the SyncStatusBloc factory, ~line 52), add:

```dart
    ..registerFactoryParam<PaymentBloc, double, void>(
      (total, _) => PaymentBloc(total: total),
    )
```

- [ ] **Step 2: Update PaymentBottomSheet to use DI**

In `features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart`, add the get_it import:

```dart
import 'package:get_it/get_it.dart';
```

Then replace line 58:

```dart
      create: (_) => PaymentBloc(total: total),
```

with:

```dart
      create: (_) => GetIt.instance<PaymentBloc>(param1: total),
```

- [ ] **Step 3: Run analysis**

```bash
melos run analyze
```

Expected: Zero errors.

- [ ] **Step 4: Run invoice feature tests**

```bash
cd features/feature_invoice && flutter test -v
```

Expected: ALL PASS (payment_bloc_test.dart creates blocs directly, not via DI, so no test changes needed).

- [ ] **Step 5: Commit**

```bash
git add features/feature_invoice/lib/src/di/invoice_injection.dart \
  features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart
git commit -m "refactor: register PaymentBloc in DI with registerFactoryParam

PaymentBloc was the only BLoC directly instantiated in a widget.
Now registered via registerFactoryParam<PaymentBloc, double, void>
for consistent DI usage across all BLoCs."
```

---

### Task 4: Migrate CartState from freezed to Equatable+Status

Replace `@freezed` with the project-standard pattern: `extends Equatable`, `CartStatus` enum, manual `copyWith()`.

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/bloc/cart_state.dart`
- Modify: `features/feature_pos/lib/src/presentation/bloc/cart_bloc.dart`
- Modify: `features/feature_pos/test/presentation/bloc/cart_bloc_test.dart`

- [ ] **Step 1: Rewrite cart_state.dart to Equatable+Status pattern**

Replace `features/feature_pos/lib/src/presentation/bloc/cart_state.dart` entirely:

```dart
import 'package:equatable/equatable.dart';
import 'package:feature_pos/src/domain/entities/cart_item.dart';
import 'package:mollar_core/mollar_core.dart';

enum CartStatus { initial, loading, success, failure }

class CartState extends Equatable {
  const CartState({
    this.orders = const {1: <CartItem>[]},
    this.activeOrderId = 1,
    this.nextOrderId = 2,
    this.status = CartStatus.initial,
    this.checkoutError,
    this.checkoutInvoiceId,
    this.navigateToClientPicker = false,
    this.f1Required = false,
    this.showPaymentSheet = false,
    this.checkoutChange = 0.0,
    this.pendingClientId,
  });

  final Map<int, List<CartItem>> orders;
  final int activeOrderId;
  final int nextOrderId;
  final CartStatus status;
  final String? checkoutError;
  final String? checkoutInvoiceId;
  final bool navigateToClientPicker;
  final bool f1Required;
  final bool showPaymentSheet;
  final double checkoutChange;
  final String? pendingClientId;

  bool get isLoading => status == CartStatus.loading;

  /// Items of the currently active order.
  List<CartItem> get items => orders[activeOrderId] ?? const [];

  /// All order IDs that have items (non-empty orders).
  List<int> get pendingOrderIds =>
      orders.entries
          .where((e) => e.value.isNotEmpty)
          .map((e) => e.key)
          .toList()
        ..sort();

  int get totalItems =>
      items.fold<int>(0, (sum, i) => sum + i.quantity);

  Money get subtotal {
    return items.fold<Money>(
      Money.zero,
      (sum, item) => sum + (item.lineTotal - item.taxAmount),
    );
  }

  Money get totalTax =>
      items.fold<Money>(Money.zero, (sum, i) => sum + i.taxAmount);

  Money get total =>
      items.fold<Money>(Money.zero, (sum, i) => sum + i.lineTotal);

  Map<IvaType, Money> get taxBreakdown {
    final map = <IvaType, Money>{};
    for (final item in items) {
      map.update(
        item.ivaType,
        (existing) => existing + item.taxAmount,
        ifAbsent: () => item.taxAmount,
      );
    }
    return map;
  }

  bool get isEmpty => items.isEmpty;

  CartState copyWith({
    Map<int, List<CartItem>>? orders,
    int? activeOrderId,
    int? nextOrderId,
    CartStatus? status,
    String? Function()? checkoutError,
    String? Function()? checkoutInvoiceId,
    bool? navigateToClientPicker,
    bool? f1Required,
    bool? showPaymentSheet,
    double? checkoutChange,
    String? Function()? pendingClientId,
  }) {
    return CartState(
      orders: orders ?? this.orders,
      activeOrderId: activeOrderId ?? this.activeOrderId,
      nextOrderId: nextOrderId ?? this.nextOrderId,
      status: status ?? this.status,
      checkoutError:
          checkoutError != null ? checkoutError() : this.checkoutError,
      checkoutInvoiceId: checkoutInvoiceId != null
          ? checkoutInvoiceId()
          : this.checkoutInvoiceId,
      navigateToClientPicker:
          navigateToClientPicker ?? this.navigateToClientPicker,
      f1Required: f1Required ?? this.f1Required,
      showPaymentSheet: showPaymentSheet ?? this.showPaymentSheet,
      checkoutChange: checkoutChange ?? this.checkoutChange,
      pendingClientId:
          pendingClientId != null ? pendingClientId() : this.pendingClientId,
    );
  }

  @override
  List<Object?> get props => [
        orders,
        activeOrderId,
        nextOrderId,
        status,
        checkoutError,
        checkoutInvoiceId,
        navigateToClientPicker,
        f1Required,
        showPaymentSheet,
        checkoutChange,
        pendingClientId,
      ];
}
```

- [ ] **Step 2: Update cart_bloc.dart — remove freezed import, update isProcessing → status**

In `features/feature_pos/lib/src/presentation/bloc/cart_bloc.dart`:

Remove the freezed-generated part file. No change needed since cart_bloc.dart doesn't import `part 'cart_state.freezed.dart'` — that's in cart_state.dart.

Replace all `isProcessing: true` with `status: CartStatus.loading` and `isProcessing: false` with `status: CartStatus.success` (or `CartStatus.failure` for errors).

Specifically, in `_onPaymentConfirmed` (line 283-284):

Replace:
```dart
    emit(state.copyWith(
      isProcessing: true,
      showPaymentSheet: false,
      checkoutError: null,
    ));
```
with:
```dart
    emit(state.copyWith(
      status: CartStatus.loading,
      showPaymentSheet: false,
      checkoutError: () => null,
    ));
```

In the failure branch (lines 321-324), replace:
```dart
      (Failure failure) => emit(state.copyWith(
        isProcessing: false,
        checkoutError: failure.message,
      )),
```
with:
```dart
      (Failure failure) => emit(state.copyWith(
        status: CartStatus.failure,
        checkoutError: () => failure.message,
      )),
```

In the success branch (lines 331-340), replace:
```dart
        emit(state.copyWith(
          orders: orders,
          activeOrderId: newId,
          nextOrderId: newId + 1,
          isProcessing: false,
          checkoutInvoiceId: sale.invoice.id,
          checkoutChange: sale.change.value,
          f1Required: false,
          pendingClientId: null,
        ));
```
with:
```dart
        emit(state.copyWith(
          orders: orders,
          activeOrderId: newId,
          nextOrderId: newId + 1,
          status: CartStatus.success,
          checkoutInvoiceId: () => sale.invoice.id,
          checkoutChange: sale.change.value,
          f1Required: false,
          pendingClientId: () => null,
        ));
```

Also update all other `copyWith` calls that set nullable fields to use the `Function()` pattern. Specifically:

Lines 59-63 (`_onProductAdded`):
```dart
    emit(state.copyWith(
      orders: _updatedOrders(items),
      checkoutError: () => null,
      checkoutInvoiceId: () => null,
    ));
```

Lines 76-80 (`_onProductWithComplements`):
```dart
    emit(state.copyWith(
      orders: _updatedOrders(items),
      checkoutError: () => null,
      checkoutInvoiceId: () => null,
    ));
```

Lines 94-98 (`_onAdHocItemAdded`):
```dart
    emit(state.copyWith(
      orders: _updatedOrders(items),
      checkoutError: () => null,
      checkoutInvoiceId: () => null,
    ));
```

Lines 226-231 (`_onCheckout` F1 branch):
```dart
      emit(state.copyWith(
        navigateToClientPicker: true,
        f1Required: true,
        checkoutError: () => null,
      ));
```

Lines 235-239 (`_onCheckout` F2 branch):
```dart
    emit(state.copyWith(
      showPaymentSheet: true,
      checkoutError: () => null,
      checkoutInvoiceId: () => null,
    ));
```

Lines 247-251 (`_onFacturaCompleta`):
```dart
    emit(state.copyWith(
      navigateToClientPicker: true,
      f1Required: false,
      checkoutError: () => null,
    ));
```

Lines 259-264 (`_onClientSelected`):
```dart
    emit(state.copyWith(
      navigateToClientPicker: false,
      pendingClientId: () => event.clientId,
      showPaymentSheet: true,
      checkoutError: () => null,
    ));
```

Lines 271-276 (`_onClientSelectionCancelled`):
```dart
    emit(state.copyWith(
      navigateToClientPicker: false,
      checkoutError: () => state.f1Required
          ? 'El total supera 3.000 €. Se requiere un cliente para factura F1.'
          : null,
    ));
```

Lines 361-365 (`_onNewOrder` existing empty):
```dart
      emit(state.copyWith(
        activeOrderId: existingEmpty,
        checkoutError: () => null,
        checkoutInvoiceId: () => null,
      ));
```

Lines 370-376 (`_onNewOrder` create new):
```dart
    emit(state.copyWith(
      orders: {...state.orders, newId: []},
      activeOrderId: newId,
      nextOrderId: newId + 1,
      checkoutError: () => null,
      checkoutInvoiceId: () => null,
    ));
```

Lines 384-388 (`_onSwitchOrder`):
```dart
    emit(state.copyWith(
      activeOrderId: event.orderId,
      checkoutError: () => null,
      checkoutInvoiceId: () => null,
    ));
```

- [ ] **Step 3: Update cart_bloc_test.dart**

In `features/feature_pos/test/presentation/bloc/cart_bloc_test.dart`:

Update the `_stateWith` helper (line 16-17):
```dart
CartState _stateWith(List<CartItem> items) =>
    CartState(orders: {1: items});
```
This stays the same — the constructor signature is compatible.

Update the `isProcessing` assertions to use `status`:

Line 278 (checkoutPressed test):
```dart
            .having((s) => s.isLoading, 'isLoading', false),
```

Lines 348-349 (paymentConfirmed loading state):
```dart
        isA<CartState>()
            .having((s) => s.isLoading, 'isLoading', true)
            .having((s) => s.showPaymentSheet, 'showPaymentSheet', false),
```

Line 362 (paymentConfirmed success state):
```dart
            .having((s) => s.isLoading, 'isLoading', false)
```

Lines 395 (paymentConfirmed loading state on failure):
```dart
        isA<CartState>()
            .having((s) => s.isLoading, 'isLoading', true),
```

Lines 398-399 (paymentConfirmed failure state):
```dart
            .having((s) => s.isLoading, 'isLoading', false)
```

- [ ] **Step 4: Delete the generated freezed file (if present)**

```bash
rm -f features/feature_pos/lib/src/presentation/bloc/cart_state.freezed.dart
```

- [ ] **Step 5: Run tests**

```bash
cd features/feature_pos && flutter test -v
```

Expected: ALL PASS

- [ ] **Step 6: Run analysis**

```bash
melos run analyze
```

Expected: Zero errors.

- [ ] **Step 7: Commit**

```bash
git add features/feature_pos/lib/src/presentation/bloc/cart_state.dart \
  features/feature_pos/lib/src/presentation/bloc/cart_bloc.dart \
  features/feature_pos/test/presentation/bloc/cart_bloc_test.dart
git commit -m "refactor: migrate CartState from freezed to Equatable+Status pattern

Replace @freezed with Equatable + CartStatus enum + manual copyWith().
Replaces boolean isProcessing with CartStatus.loading/success/failure.
All computed getters preserved unchanged."
```

---

### Task 5: Migrate PaymentState from freezed to Equatable+Status

Same pattern as CartState but simpler — synchronous state machine with `PaymentStatus { initial, confirmed }`.

**Files:**
- Modify: `features/feature_invoice/lib/src/presentation/bloc/payment_state.dart`
- Modify: `features/feature_invoice/lib/src/presentation/bloc/payment_bloc.dart`
- Modify: `features/feature_invoice/test/presentation/bloc/payment_bloc_test.dart`
- Modify: `features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart`

- [ ] **Step 1: Rewrite payment_state.dart to Equatable+Status pattern**

Replace `features/feature_invoice/lib/src/presentation/bloc/payment_state.dart` entirely:

```dart
import 'package:equatable/equatable.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

enum PaymentStatus { initial, confirmed }

class PaymentState extends Equatable {
  const PaymentState({
    required this.total,
    this.activeMethod = PaymentMethod.cash,
    this.entries = const [],
    this.currentInput = '',
    this.isSplitMode = false,
    this.status = PaymentStatus.initial,
    this.confirmedEntries,
  });

  final double total;
  final PaymentMethod activeMethod;
  final List<PaymentEntry> entries;
  final String currentInput;
  final bool isSplitMode;
  final PaymentStatus status;
  final List<PaymentEntry>? confirmedEntries;

  /// Parses [currentInput] to a double. Returns 0 if empty or unparseable.
  double get currentAmount {
    if (currentInput.isEmpty) return 0;
    return double.tryParse(currentInput) ?? 0;
  }

  /// Sum of all confirmed [entries].
  double get totalPaid =>
      entries.fold(0.0, (double s, PaymentEntry e) => s + e.amount.value);

  /// How much is still owed (from confirmed entries only).
  double get remaining => total - totalPaid;

  // ── Cash mode (non-split) helpers ──────────────────────────────────────

  /// In cash mode the numpad input is the tendered amount.
  /// Confirm is enabled when tendered >= total.
  bool get canConfirmCash => currentAmount >= total - 0.001;

  /// Change due when paying cash (tendered minus total).
  double get cashChange {
    if (!canConfirmCash) return 0;
    return currentAmount - total;
  }

  // ── Split mode helpers ─────────────────────────────────────────────────

  /// Whether all confirmed split entries fully cover the total.
  bool get canConfirmSplit => remaining <= 0.001;

  /// Change due to the customer in split mode (cash entries only).
  double get splitChange {
    if (!canConfirmSplit) return 0;
    final cashTotal = entries
        .where((PaymentEntry e) => e.method == PaymentMethod.cash)
        .fold(0.0, (double s, PaymentEntry e) => s + e.amount.value);
    if (cashTotal == 0) return 0;
    final nonCashTotal = totalPaid - cashTotal;
    final cashOwed = total - nonCashTotal;
    final changeAmount = cashTotal - cashOwed;
    return changeAmount < 0 ? 0 : changeAmount;
  }

  PaymentState copyWith({
    double? total,
    PaymentMethod? activeMethod,
    List<PaymentEntry>? entries,
    String? currentInput,
    bool? isSplitMode,
    PaymentStatus? status,
    List<PaymentEntry>? Function()? confirmedEntries,
  }) {
    return PaymentState(
      total: total ?? this.total,
      activeMethod: activeMethod ?? this.activeMethod,
      entries: entries ?? this.entries,
      currentInput: currentInput ?? this.currentInput,
      isSplitMode: isSplitMode ?? this.isSplitMode,
      status: status ?? this.status,
      confirmedEntries: confirmedEntries != null
          ? confirmedEntries()
          : this.confirmedEntries,
    );
  }

  @override
  List<Object?> get props => [
        total,
        activeMethod,
        entries,
        currentInput,
        isSplitMode,
        status,
        confirmedEntries,
      ];
}
```

- [ ] **Step 2: Update payment_bloc.dart — confirm sets status**

In `features/feature_invoice/lib/src/presentation/bloc/payment_bloc.dart`, update `_onConfirmPressed` (lines 96-117):

Replace line 102:
```dart
      emit(state.copyWith(confirmedEntries: state.entries));
```
with:
```dart
      emit(state.copyWith(
        status: PaymentStatus.confirmed,
        confirmedEntries: () => state.entries,
      ));
```

Replace line 116:
```dart
    emit(state.copyWith(confirmedEntries: [entry]));
```
with:
```dart
    emit(state.copyWith(
      status: PaymentStatus.confirmed,
      confirmedEntries: () => [entry],
    ));
```

No other changes needed — `copyWith` for non-nullable fields keeps the same API.

- [ ] **Step 3: Update payment_bottom_sheet.dart**

In `features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart`, find all references to `state.confirmedEntries` used for navigation (the `BlocListener` that pops when confirmed). These should now check `state.status == PaymentStatus.confirmed` OR continue checking `confirmedEntries != null` — both work since we set both.

Check the file for `BlocListener` patterns that check `confirmedEntries`. If they use `state.confirmedEntries != null`, they will still work unchanged since we still set `confirmedEntries`.

- [ ] **Step 4: Update payment_bloc_test.dart**

The test file constructs `PaymentState` with `const PaymentState(total: ...)`. This stays compatible since the constructor signature is the same (just with an added optional `status` field defaulting to `initial`).

All assertions checking `bloc.state.confirmedEntries` remain valid.

No test file changes needed — the existing assertions still hold.

- [ ] **Step 5: Delete the generated freezed file (if present)**

```bash
rm -f features/feature_invoice/lib/src/presentation/bloc/payment_state.freezed.dart
```

- [ ] **Step 6: Run tests**

```bash
cd features/feature_invoice && flutter test -v
```

Expected: ALL PASS

- [ ] **Step 7: Run full analysis**

```bash
melos run analyze
```

Expected: Zero errors.

- [ ] **Step 8: Commit**

```bash
git add features/feature_invoice/lib/src/presentation/bloc/payment_state.dart \
  features/feature_invoice/lib/src/presentation/bloc/payment_bloc.dart \
  features/feature_invoice/test/presentation/bloc/payment_bloc_test.dart \
  features/feature_invoice/lib/src/presentation/widgets/payment_bottom_sheet.dart
git commit -m "refactor: migrate PaymentState from freezed to Equatable+Status pattern

Replace @freezed with Equatable + PaymentStatus enum + manual copyWith().
Adds PaymentStatus { initial, confirmed } for the payment state machine.
All computed getters and existing test assertions preserved."
```

---

### Task 6: Final validation

- [ ] **Step 1: Run full workspace prepare**

```bash
melos run analyze && melos run test
```

Expected: Zero analysis errors. All tests pass across all packages.

- [ ] **Step 2: Update code review report**

In `docs/FULL_CODE_REVIEW_REPORT.md`, update the status of the fixed sections:

- Section 1.3: `mollar_sync` reclassified → PASS
- Section 2.1: `PaymentState`/`CartState` migrated → PASS
- Section 3.1: `CartBloc` already factory → PASS (was already fixed)
- Section 3.3: `PaymentBloc` in DI → PASS
- Section 5.2: `VerifyHashChainUseCase` extends UseCase → PASS
- Section 15.2: Network error handling already present → PASS (was already fixed)

Update scorecard: **11 PASS / 4 FAIL** (remaining: localization, testing, design system, barrel files)

- [ ] **Step 3: Commit report update**

```bash
git add docs/FULL_CODE_REVIEW_REPORT.md
git commit -m "docs: update code review report with architecture repair results

4 architecture violations fixed: mollar_sync reclassified, UseCase split,
PaymentBloc in DI, state pattern migration. Score: 11/15 PASS."
```
