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

  group('verify', () {
    test('returns valid for empty chain', () async {
      when(() => mockRepo.getChainForVerification(InvoiceSeries.fromTrusted('A')))
          .thenAnswer((_) async => const Right([]));

      final result = await useCase.verify(InvoiceSeries.fromTrusted('A'));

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

      when(() => mockRepo.getChainForVerification(InvoiceSeries.fromTrusted('A')))
          .thenAnswer((_) async => Right([
                link(seq: 1, hash: hash.value),
              ]));

      final result = await useCase.verify(InvoiceSeries.fromTrusted('A'));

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

      when(() => mockRepo.getChainForVerification(InvoiceSeries.fromTrusted('A')))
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

      final result = await useCase.verify(InvoiceSeries.fromTrusted('A'));
      result.fold((_) {}, (v) => expect(v.isValid, true));
    });

    test('detects tampered hash', () async {
      when(() => mockRepo.getChainForVerification(InvoiceSeries.fromTrusted('A')))
          .thenAnswer((_) async => Right([
                link(
                  seq: 1,
                  hash: 'tampered_hash_value_that_is_wrong',
                ),
              ]));

      final result = await useCase.verify(InvoiceSeries.fromTrusted('A'));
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
      // Sequence jumps from 1 to 3 (missing 2).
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

      when(() => mockRepo.getChainForVerification(InvoiceSeries.fromTrusted('A')))
          .thenAnswer((_) async => Right([
                link(seq: 1, hash: hash1.value),
                link(
                  seq: 3, // gap!
                  hash: hash3.value,
                  previousHash: hash1.value,
                  totalTax: 10.00,
                  totalAmount: 50.00,
                  generatedAt: '2027-01-15T20:00:00+01:00',
                ),
              ]));

      final result = await useCase.verify(InvoiceSeries.fromTrusted('A'));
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

      when(() => mockRepo.getChainForVerification(InvoiceSeries.fromTrusted('A')))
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

      final result = await useCase.verify(InvoiceSeries.fromTrusted('A'));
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
      // hash2 is correct but its storedPreviousHash is wrong
      final wrongPrevious = 'aaaa' * 16; // 64 chars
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

      when(() => mockRepo.getChainForVerification(InvoiceSeries.fromTrusted('A')))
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

      final result = await useCase.verify(InvoiceSeries.fromTrusted('A'));
      result.fold((_) {}, (v) {
        expect(v.isValid, false);
        expect(v.brokenLinks.length, 1);
        expect(v.brokenLinks.first.sequenceNumber, 2);
      });
    });
  });

  group('verifyAll', () {
    test('propagates failure message when series fails to load', () async {
      when(() => mockRepo.getAllSeriesPrefixes()).thenAnswer(
        (_) async => Right([InvoiceSeries.fromTrusted('A')]),
      );
      when(() => mockRepo.getChainForVerification(InvoiceSeries.fromTrusted('A')))
          .thenAnswer(
        (_) async => const Left(CacheFailure('DB connection lost')),
      );

      final result = await useCase.verifyAll();
      result.fold((_) {}, (results) {
        expect(results.length, 1);
        expect(results.first.isValid, false);
        expect(
          results.first.brokenLinks.first.reason,
          contains('DB connection lost'),
        );
      });
    });
  });
}
