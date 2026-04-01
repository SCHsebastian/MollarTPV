import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockInvoiceRepository extends Mock implements InvoiceRepository {}

class MockBusinessConfigRepository extends Mock
    implements BusinessConfigRepository {}

class MockEventBus extends Mock implements EventBus {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      InvoiceVoided(
        invoiceId: '',
        anulacionHash: InvoiceHash.fromTrusted('a' * 64),
      ),
    );
  });

  late VoidInvoiceUseCase useCase;
  late MockInvoiceRepository mockInvoiceRepo;
  late MockBusinessConfigRepository mockConfigRepo;
  late MockEventBus mockEventBus;

  setUp(() {
    mockInvoiceRepo = MockInvoiceRepository();
    mockConfigRepo = MockBusinessConfigRepository();
    mockEventBus = MockEventBus();
    useCase = VoidInvoiceUseCase(
      invoiceRepository: mockInvoiceRepo,
      businessConfigRepository: mockConfigRepo,
      eventBus: mockEventBus,
    );

    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});
  });

  group('VoidInvoiceUseCase', () {
    test('returns ValidationFailure when invoice is not paid', () async {
      when(() => mockInvoiceRepo.getInvoiceById('inv-1'))
          .thenAnswer((_) async => Right(_invoiceWithStatus(
                InvoiceStatus.issued,
              )));

      final result = await useCase('inv-1');

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
      verifyNever(() => mockConfigRepo.getConfig());
      verifyNever(() => mockEventBus.publish(any()));
    });

    test('returns ValidationFailure when invoice is already annulled',
        () async {
      when(() => mockInvoiceRepo.getInvoiceById('inv-1'))
          .thenAnswer((_) async => Right(_invoiceWithStatus(
                InvoiceStatus.annulled,
              )));

      final result = await useCase('inv-1');

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('returns ValidationFailure when business config is null', () async {
      when(() => mockInvoiceRepo.getInvoiceById('inv-1'))
          .thenAnswer((_) async => Right(
                _invoiceWithStatus(InvoiceStatus.paid),
              ));
      when(() => mockConfigRepo.getConfig())
          .thenAnswer((_) async => const Right(null));

      final result = await useCase('inv-1');

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('returns ValidationFailure when clock is behind last timestamp',
        () async {
      final futureTs = DateTime.now().add(const Duration(hours: 1));

      when(() => mockInvoiceRepo.getInvoiceById('inv-1'))
          .thenAnswer((_) async => Right(
                _invoiceWithStatus(InvoiceStatus.paid),
              ));
      when(() => mockConfigRepo.getConfig())
          .thenAnswer((_) async => Right(_sampleConfig()));
      when(() => mockInvoiceRepo
              .getLastInvoiceTimestamp(InvoiceSeries.fromTrusted('A')))
          .thenAnswer((_) async => Right(futureTs));

      final result = await useCase('inv-1');

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('delegates to repository when all validations pass', () async {
      final voidedInvoice = _invoiceWithStatus(InvoiceStatus.annulled);
      final anulacionHash = InvoiceHash.fromTrusted('a' * 64);

      when(() => mockInvoiceRepo.getInvoiceById('inv-1'))
          .thenAnswer((_) async => Right(
                _invoiceWithStatus(InvoiceStatus.paid),
              ));
      when(() => mockConfigRepo.getConfig())
          .thenAnswer((_) async => Right(_sampleConfig()));
      when(() => mockInvoiceRepo
              .getLastInvoiceTimestamp(InvoiceSeries.fromTrusted('A')))
          .thenAnswer((_) async => const Right(null));
      when(() => mockInvoiceRepo.voidInvoice(
            invoiceId: any(named: 'invoiceId'),
            nif: any(named: 'nif'),
            generatedAt: any(named: 'generatedAt'),
          )).thenAnswer((_) async => Right(VoidResult(
            voidedInvoice: voidedInvoice,
            anulacionHash: anulacionHash,
          )));

      final result = await useCase('inv-1');

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected success'),
        (voidResult) {
          expect(voidResult.anulacionHash, anulacionHash);
          expect(voidResult.voidedInvoice.status, InvoiceStatus.annulled);
        },
      );

      verify(() => mockInvoiceRepo.voidInvoice(
            invoiceId: 'inv-1',
            nif: '12345678Z',
            generatedAt: any(named: 'generatedAt'),
          )).called(1);
      verify(() => mockEventBus.publish(any(that: isA<InvoiceVoided>())))
          .called(1);
    });

    test('passes NIF from business config to repository', () async {
      final voidedInvoice = _invoiceWithStatus(InvoiceStatus.annulled);

      when(() => mockInvoiceRepo.getInvoiceById('inv-1'))
          .thenAnswer((_) async => Right(
                _invoiceWithStatus(InvoiceStatus.paid),
              ));
      when(() => mockConfigRepo.getConfig())
          .thenAnswer((_) async => Right(_sampleConfig()));
      when(() => mockInvoiceRepo
              .getLastInvoiceTimestamp(InvoiceSeries.fromTrusted('A')))
          .thenAnswer((_) async => const Right(null));
      when(() => mockInvoiceRepo.voidInvoice(
            invoiceId: any(named: 'invoiceId'),
            nif: any(named: 'nif'),
            generatedAt: any(named: 'generatedAt'),
          )).thenAnswer((_) async => Right(VoidResult(
            voidedInvoice: voidedInvoice,
            anulacionHash: InvoiceHash.fromTrusted('b' * 64),
          )));

      await useCase('inv-1');

      final captured = verify(() => mockInvoiceRepo.voidInvoice(
            invoiceId: any(named: 'invoiceId'),
            nif: captureAny(named: 'nif'),
            generatedAt: any(named: 'generatedAt'),
          )).captured;

      expect(captured.single, '12345678Z');
    });

    test('clock guard passes when last timestamp is null', () async {
      final voidedInvoice = _invoiceWithStatus(InvoiceStatus.annulled);

      when(() => mockInvoiceRepo.getInvoiceById('inv-1'))
          .thenAnswer((_) async => Right(
                _invoiceWithStatus(InvoiceStatus.paid),
              ));
      when(() => mockConfigRepo.getConfig())
          .thenAnswer((_) async => Right(_sampleConfig()));
      when(() => mockInvoiceRepo
              .getLastInvoiceTimestamp(InvoiceSeries.fromTrusted('A')))
          .thenAnswer((_) async => const Right(null));
      when(() => mockInvoiceRepo.voidInvoice(
            invoiceId: any(named: 'invoiceId'),
            nif: any(named: 'nif'),
            generatedAt: any(named: 'generatedAt'),
          )).thenAnswer((_) async => Right(VoidResult(
            voidedInvoice: voidedInvoice,
            anulacionHash: InvoiceHash.fromTrusted('c' * 64),
          )));

      final result = await useCase('inv-1');

      expect(result.isRight(), true);
    });
  });
}

Invoice _invoiceWithStatus(InvoiceStatus status) => Invoice(
      id: 'inv-1',
      seriesPrefix: InvoiceSeries.fromTrusted('A'),
      sequentialNumber: 1,
      invoiceType: InvoiceType.f2,
      lineItems: [
        InvoiceLineItem(
          description: 'Haircut',
          quantity: 1,
          unitPrice: Money.fromTrusted(25),
          ivaType: IvaType.general,
        ),
      ],
      taxBreakdowns: [
        TaxBreakdown(
          ivaType: IvaType.general,
          tipoImpositivo: 21,
          baseImponible: Money.fromTrusted(20.66),
          cuotaIva: Money.fromTrusted(4.34),
        ),
      ],
      totalAmount: Money.fromTrusted(25),
      totalTax: Money.fromTrusted(4.34),
      issuedAt: DateTime(2026, 3, 24),
      generatedAt: DateTime(2026, 3, 24),
      status: status,
    );

BusinessConfig _sampleConfig() => BusinessConfig(
      nif: SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Exception()),
      nombreRazon: 'Test Business',
      street: 'Calle Test 1',
      postalCode: '07001',
      city: 'Palma',
      province: Province.fromCode('07')!,
      invoiceSeriesPrefix: InvoiceSeries.fromTrusted('A'),
      installationNumber: '001',
      softwareId: 'MOLLAR01',
      softwareVersion: '1.0.0',
    );
