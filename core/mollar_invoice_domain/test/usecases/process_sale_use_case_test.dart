import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockIssueInvoiceUseCase extends Mock implements IssueInvoiceUseCase {}

class MockSubmitInvoiceUseCase extends Mock implements SubmitInvoiceUseCase {}

class MockEventBus extends Mock implements EventBus {}

void main() {
  setUpAll(() {
    registerFallbackValue(const IssueInvoiceParams(
      lineItems: [],
      invoiceType: InvoiceType.f2,
    ));
    registerFallbackValue(const SubmitInvoiceParams(invoiceId: ''));
    registerFallbackValue(
      InvoiceIssued(
        invoiceId: '',
        seriesPrefix: '',
        invoiceType: '',
        totalAmount: 0,
      ),
    );
  });

  late ProcessSaleUseCase useCase;
  late MockIssueInvoiceUseCase mockIssueInvoice;
  late MockSubmitInvoiceUseCase mockSubmitInvoice;
  late MockEventBus mockEventBus;

  setUp(() {
    mockIssueInvoice = MockIssueInvoiceUseCase();
    mockSubmitInvoice = MockSubmitInvoiceUseCase();
    mockEventBus = MockEventBus();
    when(() => mockSubmitInvoice(any()))
        .thenAnswer((_) async => const Right(null));
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});
    useCase = ProcessSaleUseCase(
      issueInvoice: mockIssueInvoice,
      submitInvoice: mockSubmitInvoice,
      eventBus: mockEventBus,
    );
  });

  final sampleLineItems = [
    InvoiceLineItem(
      description: 'Haircut',
      quantity: 1,
      unitPrice: Money.fromTrusted(25),
      ivaType: IvaType.general,
    ),
  ];

  Invoice sampleInvoice() => Invoice(
        id: 'test-id',
        seriesPrefix: InvoiceSeries.fromTrusted('A'),
        sequentialNumber: 1,
        invoiceType: InvoiceType.f2,
        lineItems: sampleLineItems,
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

  void stubIssueInvoiceSuccess() {
    when(() => mockIssueInvoice(any()))
        .thenAnswer((_) async => Right(sampleInvoice()));
  }

  group('ProcessSaleUseCase — payment validation', () {
    test('insufficient payment returns ValidationFailure', () async {
      final result = await useCase(ProcessSaleParams(
        lineItems: sampleLineItems,
        invoiceType: InvoiceType.f2,
        payments: [
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(10)),
        ],
      ));

      expect(result.isLeft(), true);
      result.fold(
        (Failure failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
      verifyNever(() => mockIssueInvoice(any()));
      verifyNever(() => mockEventBus.publish(any()));
    });

    test('card payment exceeding total returns ValidationFailure', () async {
      // Card total (30€) > invoice total (25€) — card cannot produce change.
      final result = await useCase(ProcessSaleParams(
        lineItems: sampleLineItems,
        invoiceType: InvoiceType.f2,
        payments: [
          PaymentEntry(method: PaymentMethod.card, amount: Money.fromTrusted(30)),
        ],
      ));

      expect(result.isLeft(), true);
      result.fold(
        (Failure failure) => expect(failure, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
      verifyNever(() => mockIssueInvoice(any()));
      verifyNever(() => mockEventBus.publish(any()));
    });

    test('exact cash payment produces zero change and issues invoice',
        () async {
      stubIssueInvoiceSuccess();

      final result = await useCase(ProcessSaleParams(
        lineItems: sampleLineItems,
        invoiceType: InvoiceType.f2,
        payments: [
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(25)),
        ],
      ));

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected success'),
        (SaleResult saleResult) {
          expect(saleResult.change.value, closeTo(0.0, 0.001));
          expect(saleResult.invoice.totalAmount, Money.fromTrusted(25));
        },
      );
      verify(() => mockEventBus.publish(any(that: isA<InvoiceIssued>())))
          .called(1);
      verify(() => mockEventBus.publish(any(that: isA<PaymentApplied>())))
          .called(1);
    });

    test('cash overpayment returns correct change', () async {
      stubIssueInvoiceSuccess();

      // Pay 30€ cash for a 25€ bill → change = 5€.
      final result = await useCase(ProcessSaleParams(
        lineItems: sampleLineItems,
        invoiceType: InvoiceType.f2,
        payments: [
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(30)),
        ],
      ));

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected success'),
        (SaleResult saleResult) =>
            expect(saleResult.change.value, closeTo(5.0, 0.001)),
      );
    });

    test('split payment (cash + card) covering total exactly works', () async {
      stubIssueInvoiceSuccess();

      // 10€ card + 15€ cash = 25€ exact → change = 0.
      final result = await useCase(ProcessSaleParams(
        lineItems: sampleLineItems,
        invoiceType: InvoiceType.f2,
        payments: [
          PaymentEntry(method: PaymentMethod.card, amount: Money.fromTrusted(10)),
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(15)),
        ],
      ));

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected success'),
        (SaleResult saleResult) =>
            expect(saleResult.change.value, closeTo(0.0, 0.001)),
      );
      verify(() => mockEventBus.publish(any(that: isA<InvoiceIssued>())))
          .called(1);
      verify(() => mockEventBus.publish(any(that: isA<PaymentApplied>())))
          .called(2);
    });

    test('split payment with cash overpayment returns correct change',
        () async {
      stubIssueInvoiceSuccess();

      // 10€ card + 20€ cash = 30€ paid, 25€ total → change = 5€.
      final result = await useCase(ProcessSaleParams(
        lineItems: sampleLineItems,
        invoiceType: InvoiceType.f2,
        payments: [
          PaymentEntry(method: PaymentMethod.card, amount: Money.fromTrusted(10)),
          PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(20)),
        ],
      ));

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected success'),
        (SaleResult saleResult) =>
            expect(saleResult.change.value, closeTo(5.0, 0.001)),
      );
    });

    test('delegates correct params to IssueInvoiceUseCase', () async {
      stubIssueInvoiceSuccess();

      final payments = [
        PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(25)),
      ];

      await useCase(ProcessSaleParams(
        lineItems: sampleLineItems,
        invoiceType: InvoiceType.f2,
        payments: payments,
        clientId: 'client-1',
      ));

      final captured =
          verify(() => mockIssueInvoice(captureAny())).captured.single
              as IssueInvoiceParams;

      expect(captured.lineItems, sampleLineItems);
      expect(captured.invoiceType, InvoiceType.f2);
      expect(captured.clientId, 'client-1');
      expect(captured.payments, payments);
    });
  });
}
