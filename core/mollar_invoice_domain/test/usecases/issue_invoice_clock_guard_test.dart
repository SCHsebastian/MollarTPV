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
  late MockInvoiceRepository mockRepo;
  late MockBusinessConfigRepository mockConfigRepo;
  late MockEventBus mockEventBus;
  late IssueInvoiceUseCase useCase;

  setUp(() {
    mockRepo = MockInvoiceRepository();
    mockConfigRepo = MockBusinessConfigRepository();
    mockEventBus = MockEventBus();
    useCase = IssueInvoiceUseCase(
      invoiceRepository: mockRepo,
      businessConfigRepository: mockConfigRepo,
      eventBus: mockEventBus,
    );

    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});
  });

  setUpAll(() {
    registerFallbackValue(InvoiceType.f2);
    registerFallbackValue(const <InvoiceLineItem>[]);
    registerFallbackValue(const <TaxBreakdown>[]);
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

  BusinessConfig config() => BusinessConfig(
        nif: SpanishTaxId.parse('12345678Z')
            .getOrElse((_) => throw Exception()),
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

  final sampleItems = [
    InvoiceLineItem(
      description: 'Test',
      quantity: 1,
      unitPrice: Money.fromTrusted(10),
      ivaType: IvaType.general,
    ),
  ];

  test('blocks issuance when clock is behind last invoice', () async {
    final futureTime = DateTime.now().add(const Duration(hours: 1));

    when(() => mockConfigRepo.getConfig())
        .thenAnswer((_) async => Right(config()));
    when(() => mockRepo.getLastInvoiceTimestamp(any()))
        .thenAnswer((_) async => Right(futureTime));

    final result = await useCase(IssueInvoiceParams(
      lineItems: sampleItems,
      invoiceType: InvoiceType.f2,
    ));

    expect(result.isLeft(), true);
    result.fold(
      (failure) => expect(failure, isA<ValidationFailure>()),
      (_) => fail('Expected Left'),
    );
  });

  test('allows issuance when no previous invoices exist', () async {
    when(() => mockConfigRepo.getConfig())
        .thenAnswer((_) async => Right(config()));
    when(() => mockRepo.getLastInvoiceTimestamp(any()))
        .thenAnswer((_) async => const Right(null));
    when(() => mockRepo.issueInvoice(
          lineItems: any(named: 'lineItems'),
          invoiceType: any(named: 'invoiceType'),
          clientId: any(named: 'clientId'),
          seriesPrefix: any(named: 'seriesPrefix'),
          taxBreakdowns: any(named: 'taxBreakdowns'),
          totalAmount: any(named: 'totalAmount'),
          totalTax: any(named: 'totalTax'),
          nif: any(named: 'nif'),
          generatedAt: any(named: 'generatedAt'),
        )).thenAnswer((_) async => Right(Invoice(
          id: 'test',
          seriesPrefix: InvoiceSeries.fromTrusted('A'),
          sequentialNumber: 1,
          invoiceType: InvoiceType.f2,
          lineItems: const [],
          taxBreakdowns: const [],
          totalAmount: Money.fromTrusted(10),
          totalTax: Money.fromTrusted(1.74),
          issuedAt: DateTime.now(),
          generatedAt: DateTime.now(),
          status: InvoiceStatus.issued,
        )));

    final result = await useCase(IssueInvoiceParams(
      lineItems: sampleItems,
      invoiceType: InvoiceType.f2,
    ));

    expect(result.isRight(), true);
  });
}
