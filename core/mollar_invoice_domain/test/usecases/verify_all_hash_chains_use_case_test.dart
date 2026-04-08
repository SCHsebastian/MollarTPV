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
  late MockVerifyHashChainUseCase mockVerifyHashChain;
  late VerifyAllHashChainsUseCase useCase;

  setUpAll(() {
    registerFallbackValue(InvoiceSeries.fromTrusted('A'));
    registerFallbackValue(const NoParams());
  });

  setUp(() {
    mockRepo = MockInvoiceHashRepository();
    mockVerifyHashChain = MockVerifyHashChainUseCase();
    useCase = VerifyAllHashChainsUseCase(
      hashRepository: mockRepo,
      verifyHashChain: mockVerifyHashChain,
    );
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

    test('returns verification results for two valid series', () async {
      final seriesA = InvoiceSeries.fromTrusted('A');
      final seriesB = InvoiceSeries.fromTrusted('B');

      when(() => mockRepo.getAllSeriesPrefixes())
          .thenAnswer((_) async => Right([seriesA, seriesB]));

      when(() => mockVerifyHashChain(seriesA)).thenAnswer(
        (_) async => Right(ChainVerificationResult(
          seriesPrefix: seriesA,
          totalLinks: 3,
          brokenLinks: const [],
        )),
      );
      when(() => mockVerifyHashChain(seriesB)).thenAnswer(
        (_) async => Right(ChainVerificationResult(
          seriesPrefix: seriesB,
          totalLinks: 2,
          brokenLinks: const [],
        )),
      );

      final result = await useCase(const NoParams());

      expect(result.isRight(), true);
      result.fold((_) {}, (results) {
        expect(results.length, 2);
        expect(results[0].isValid, true);
        expect(results[0].totalLinks, 3);
        expect(results[1].isValid, true);
        expect(results[1].totalLinks, 2);
      });
    });

    test('reports broken chain when single series fails to load', () async {
      final seriesA = InvoiceSeries.fromTrusted('A');

      when(() => mockRepo.getAllSeriesPrefixes())
          .thenAnswer((_) async => Right([seriesA]));

      when(() => mockVerifyHashChain(seriesA)).thenAnswer(
        (_) async => const Left(CacheFailure('DB connection lost')),
      );

      final result = await useCase(const NoParams());

      expect(result.isRight(), true);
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
      when(() => mockRepo.getAllSeriesPrefixes()).thenAnswer(
        (_) async => const Left(CacheFailure('Database unavailable')),
      );

      final result = await useCase(const NoParams());

      expect(result.isLeft(), true);
      result.fold(
        (failure) => expect(failure.message, 'Database unavailable'),
        (_) {},
      );
    });
  });
}
