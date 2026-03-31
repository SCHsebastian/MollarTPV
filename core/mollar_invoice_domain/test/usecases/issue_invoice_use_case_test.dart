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
    registerFallbackValue(InvoiceType.f2);
    registerFallbackValue(<InvoiceLineItem>[]);
    registerFallbackValue(<TaxBreakdown>[]);
    registerFallbackValue(InvoiceSeries.fromTrusted('A'));
    registerFallbackValue(Money.fromTrusted(0));
    registerFallbackValue(
      InvoiceIssued(
        invoiceId: '',
        seriesPrefix: '',
        invoiceType: '',
        totalAmount: 0,
      ),
    );
  });

  late IssueInvoiceUseCase useCase;
  late MockInvoiceRepository mockInvoiceRepo;
  late MockBusinessConfigRepository mockConfigRepo;
  late MockEventBus mockEventBus;

  setUp(() {
    mockInvoiceRepo = MockInvoiceRepository();
    mockConfigRepo = MockBusinessConfigRepository();
    mockEventBus = MockEventBus();
    useCase = IssueInvoiceUseCase(
      invoiceRepository: mockInvoiceRepo,
      businessConfigRepository: mockConfigRepo,
      eventBus: mockEventBus,
    );

    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    // Default: no previous invoices (clock guard passes).
    when(() => mockInvoiceRepo.getLastInvoiceTimestamp(any()))
        .thenAnswer((_) async => const Right(null));
  });

  final sampleLineItems = [
    InvoiceLineItem(
      description: 'Haircut',
      quantity: 1,
      unitPrice: Money.fromTrusted(25),
      ivaType: IvaType.general,
    ),
  ];

  test('should reject F2 invoice when total > 3000€', () async {
    final expensiveItems = [
      InvoiceLineItem(
        description: 'Expensive service',
        quantity: 1,
        unitPrice: Money.fromTrusted(3500),
        ivaType: IvaType.general,
      ),
    ];

    final result = await useCase(IssueInvoiceParams(
      lineItems: expensiveItems,
      invoiceType: InvoiceType.f2,
    ));

    expect(result.isLeft(), true);
    result.fold(
      (failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('Should have returned failure'),
    );
    verifyNever(() => mockEventBus.publish(any()));
  });

  test('should reject F1 invoice without clientId', () async {
    final result = await useCase(IssueInvoiceParams(
      lineItems: sampleLineItems,
      invoiceType: InvoiceType.f1,
    ));

    expect(result.isLeft(), true);
    result.fold(
      (failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('Should have returned failure'),
    );
    verifyNever(() => mockEventBus.publish(any()));
  });

  test('should issue F2 invoice successfully', () async {
    when(() => mockConfigRepo.getConfig()).thenAnswer(
      (_) async => Right(_sampleConfig()),
    );

    final invoice = _sampleInvoice();
    when(() => mockInvoiceRepo.issueInvoice(
          lineItems: any(named: 'lineItems'),
          invoiceType: any(named: 'invoiceType'),
          clientId: any(named: 'clientId'),
          seriesPrefix: any(named: 'seriesPrefix'),
          taxBreakdowns: any(named: 'taxBreakdowns'),
          totalAmount: any(named: 'totalAmount'),
          totalTax: any(named: 'totalTax'),
          nif: any(named: 'nif'),
          generatedAt: any(named: 'generatedAt'),
        )).thenAnswer((_) async => Right(invoice));

    final result = await useCase(IssueInvoiceParams(
      lineItems: sampleLineItems,
      invoiceType: InvoiceType.f2,
    ));

    expect(result.isRight(), true);
    verify(() => mockEventBus.publish(any(that: isA<InvoiceIssued>())))
        .called(1);
  });

  test('should read seriesPrefix from BusinessConfig', () async {
    when(() => mockConfigRepo.getConfig()).thenAnswer(
      (_) async => Right(_sampleConfig()),
    );

    final invoice = _sampleInvoice();
    when(() => mockInvoiceRepo.issueInvoice(
          lineItems: any(named: 'lineItems'),
          invoiceType: any(named: 'invoiceType'),
          clientId: any(named: 'clientId'),
          seriesPrefix: any(named: 'seriesPrefix'),
          taxBreakdowns: any(named: 'taxBreakdowns'),
          totalAmount: any(named: 'totalAmount'),
          totalTax: any(named: 'totalTax'),
          nif: any(named: 'nif'),
          generatedAt: any(named: 'generatedAt'),
        )).thenAnswer((_) async => Right(invoice));

    await useCase(IssueInvoiceParams(
      lineItems: sampleLineItems,
      invoiceType: InvoiceType.f2,
    ));

    verify(() => mockInvoiceRepo.issueInvoice(
          lineItems: any(named: 'lineItems'),
          invoiceType: InvoiceType.f2,
          clientId: null,
          seriesPrefix: InvoiceSeries.fromTrusted('A'),
          taxBreakdowns: any(named: 'taxBreakdowns'),
          totalAmount: any(named: 'totalAmount'),
          totalTax: any(named: 'totalTax'),
          nif: '12345678Z',
          generatedAt: any(named: 'generatedAt'),
        )).called(1);
  });

  test('should fail if BusinessConfig not configured', () async {
    when(() => mockConfigRepo.getConfig()).thenAnswer(
      (_) async => const Right(null),
    );

    final result = await useCase(IssueInvoiceParams(
      lineItems: sampleLineItems,
      invoiceType: InvoiceType.f2,
    ));

    expect(result.isLeft(), true);
    verifyNever(() => mockEventBus.publish(any()));
  });
}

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

Invoice _sampleInvoice() => Invoice(
      id: 'test-id',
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
      status: InvoiceStatus.issued,
    );
