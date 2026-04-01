// Reason: this file uses redundant argument values intentionally for test
// clarity and readability.
// ignore_for_file: avoid_redundant_argument_values

import 'package:drift/native.dart';
import 'package:feature_invoice/src/data/datasources/invoice_dao.dart';
import 'package:feature_invoice/src/data/datasources/invoice_database.dart';
import 'package:feature_invoice/src/data/repositories/invoice_hash_repository_impl.dart';
import 'package:feature_invoice/src/data/repositories/invoice_repository_impl.dart';
import 'package:feature_invoice/src/services/receipt_pdf_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

// ─── Mocks ───────────────────────────────────────────────────────────────────

class _MockBusinessConfigRepository extends Mock
    implements BusinessConfigRepository {}

class _MockReceiptPdfBuilder extends Mock implements ReceiptPdfBuilder {}

class _MockSubmitInvoiceUseCase extends Mock implements SubmitInvoiceUseCase {}

class _MockEventBus extends Mock implements EventBus {}

// ─── Helpers ─────────────────────────────────────────────────────────────────

/// A single haircut line item (F2-safe at 25€).
final _haircut = InvoiceLineItem(
  description: 'Haircut',
  quantity: 1,
  unitPrice: Money.fromTrusted(25),
  ivaType: IvaType.general,
);

/// A service line item with total > 3000€ (exceeds F2 and R5 limits).
final _expensiveService = InvoiceLineItem(
  description: 'Luxury Treatment',
  quantity: 1,
  unitPrice: Money.fromTrusted(3500),
  ivaType: IvaType.general,
);

/// Builds a valid [BusinessConfig] for tests.
///
/// Cannot be const because [SpanishTaxId] has no public const constructor.
BusinessConfig _testConfig() => BusinessConfig(
      nif: SpanishTaxId.parse('12345678Z').getOrElse(
        (_) => throw Exception('Invalid NIF in test setup'),
      ),
      nombreRazon: 'Test Business SL',
      street: 'Calle Mayor 1',
      postalCode: '07001',
      city: 'Palma',
      province: Province.fromCode('07')!,
      invoiceSeriesPrefix: InvoiceSeries.fromTrusted('A'),
      installationNumber: '001',
      softwareId: 'MOLLAR-01',
      softwareVersion: '1.0.0',
    );

/// Convenience: confirms a result is Right, returns the value, or throws.
T _unwrap<T>(Either<Failure, T> result, [String? label]) =>
    result.getOrElse(
      (f) => throw Exception('${label ?? 'Expected Right'}: $f'),
    );

// ─── Tests ───────────────────────────────────────────────────────────────────

void main() {
  setUpAll(() {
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

  late InvoiceDatabase db;
  late InvoiceDao dao;
  late InvoiceRepositoryImpl repository;
  late InvoiceHashRepositoryImpl hashRepository;
  late _MockBusinessConfigRepository mockConfigRepo;

  // Use cases
  late IssueInvoiceUseCase issueInvoiceUseCase;
  late _MockSubmitInvoiceUseCase mockSubmitInvoice;
  late _MockEventBus mockEventBus;
  late ProcessSaleUseCase processSaleUseCase;
  late VoidInvoiceUseCase voidInvoiceUseCase;
  late IssueRectificativaUseCase issueRectificativaUseCase;
  late VerifyHashChainUseCase verifyHashChainUseCase;

  setUp(() {
    db = InvoiceDatabase(NativeDatabase.memory());
    dao = InvoiceDao(db);
    mockConfigRepo = _MockBusinessConfigRepository();

    when(() => mockConfigRepo.getConfig()).thenAnswer(
      (_) async => Right(_testConfig()),
    );

    // REAL Drift DB + REAL hash service — only external deps are mocked.
    repository = InvoiceRepositoryImpl(
      invoiceDao: dao,
      hashService: const InvoiceHashService(),
      configRepository: mockConfigRepo,
      qrService: const InvoiceQrService(),
      pdfBuilder: _MockReceiptPdfBuilder(),
    );

    hashRepository = InvoiceHashRepositoryImpl(invoiceDao: dao);

    mockEventBus = _MockEventBus();
    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});

    issueInvoiceUseCase = IssueInvoiceUseCase(
      invoiceRepository: repository,
      businessConfigRepository: mockConfigRepo,
      eventBus: mockEventBus,
    );

    mockSubmitInvoice = _MockSubmitInvoiceUseCase();
    when(() => mockSubmitInvoice(any()))
        .thenAnswer((_) async => const Right(null));

    processSaleUseCase = ProcessSaleUseCase(
      issueInvoice: issueInvoiceUseCase,
      submitInvoice: mockSubmitInvoice,
      eventBus: mockEventBus,
    );

    voidInvoiceUseCase = VoidInvoiceUseCase(
      invoiceRepository: repository,
      businessConfigRepository: mockConfigRepo,
      eventBus: mockEventBus,
    );

    issueRectificativaUseCase = IssueRectificativaUseCase(
      invoiceRepository: repository,
      businessConfigRepository: mockConfigRepo,
      eventBus: mockEventBus,
    );

    verifyHashChainUseCase = VerifyHashChainUseCase(
      hashRepository: hashRepository,
      hashService: const InvoiceHashService(),
    );
  });

  tearDown(() => db.close());

  // ─── 1. Checkout with cash payment ──────────────────────────────────────

  group('SP5 — 1. Checkout with cash payment', () {
    test(
      'invoice status = paid, payment records stored, hash chain record exists',
      () async {
        final result = await processSaleUseCase(
          ProcessSaleParams(
            lineItems: [_haircut],
            invoiceType: InvoiceType.f2,
            payments: [
              PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(25)),
            ],
          ),
        );

        expect(result.isRight(), true);

        final sale = _unwrap(result, 'processSale');
        final invoice = sale.invoice;

        // Status
        expect(invoice.status, InvoiceStatus.paid);

        // Payment record stored
        expect(invoice.payments.length, 1);
        expect(invoice.payments.first.method, PaymentMethod.cash);
        expect(invoice.payments.first.amount.value, closeTo(25, 0.001));

        // Hash chain record exists and is valid 64-char hex
        expect(invoice.currentHash, isNotNull);
        expect(invoice.currentHash!.value.length, 64);

        // Exact cash — no change
        expect(sale.change.value, closeTo(0, 0.001));
      },
    );
  });

  // ─── 2. Checkout with split payment (cash + card) ──────────────────────────

  group('SP5 — 2. Checkout with split payment (cash + card)', () {
    test(
      'both payment records stored, total payments >= total amount',
      () async {
        const cashAmount = 15.0;
        const cardAmount = 10.0;

        final result = await processSaleUseCase(
          ProcessSaleParams(
            lineItems: [_haircut],
            invoiceType: InvoiceType.f2,
            payments: [
              PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(cashAmount)),
              PaymentEntry(method: PaymentMethod.card, amount: Money.fromTrusted(cardAmount)),
            ],
          ),
        );

        expect(result.isRight(), true);

        final sale = _unwrap(result, 'processSale');
        final invoice = sale.invoice;

        expect(invoice.status, InvoiceStatus.paid);

        // Both payment records present
        expect(invoice.payments.length, 2);

        final cashEntry = invoice.payments
            .firstWhere((p) => p.method == PaymentMethod.cash);
        final cardEntry = invoice.payments
            .firstWhere((p) => p.method == PaymentMethod.card);

        expect(cashEntry.amount.value, closeTo(cashAmount, 0.001));
        expect(cardEntry.amount.value, closeTo(cardAmount, 0.001));

        // Total payments >= total invoice amount
        final totalPaid = invoice.payments
            .fold<double>(0, (sum, p) => sum + p.amount.value);
        expect(
          totalPaid,
          greaterThanOrEqualTo(invoice.totalAmount.value - 0.001),
        );
      },
    );
  });

  // ─── 3. Void invoice ─────────────────────────────────────────────────────

  group('SP5 — 3. Void invoice', () {
    test(
      'status = annulled, anulación hash in chain, chain verification passes',
      () async {
        // 1. Issue and pay an invoice.
        final saleResult = await processSaleUseCase(
          ProcessSaleParams(
            lineItems: [_haircut],
            invoiceType: InvoiceType.f2,
            payments: [
              PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(25)),
            ],
          ),
        );
        final invoice = _unwrap(saleResult, 'processSale').invoice;

        // 2. Void it.
        final voidResult = await voidInvoiceUseCase(invoice.id);

        expect(voidResult.isRight(), true);

        final voided = _unwrap(voidResult, 'voidInvoice');

        // Status updated to annulled.
        expect(voided.voidedInvoice.status, InvoiceStatus.annulled);

        // Anulación hash is a valid 64-char hex string.
        expect(voided.anulacionHash, isNotNull);
        expect(voided.anulacionHash.value.length, 64);

        // Chain now has 2 links: alta + anulacion.
        final chainResult =
            await verifyHashChainUseCase.verify(invoice.seriesPrefix);
        final chain = _unwrap(chainResult, 'verifyChain');

        expect(chain.totalLinks, 2);
        expect(chain.isValid, true);
      },
    );

    test('cannot void an already-annulled invoice', () async {
      // Issue + pay.
      final saleResult = await processSaleUseCase(
        ProcessSaleParams(
          lineItems: [_haircut],
          invoiceType: InvoiceType.f2,
          payments: [
            PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(25)),
          ],
        ),
      );
      final invoice = _unwrap(saleResult, 'processSale').invoice;

      // First void.
      await voidInvoiceUseCase(invoice.id);

      // Second void attempt must fail.
      final secondVoid = await voidInvoiceUseCase(invoice.id);

      expect(secondVoid.isLeft(), true);
      final failure =
          secondVoid.getLeft().getOrElse(() => throw Exception());
      expect(failure, isA<ValidationFailure>());
    });
  });

  // ─── 4. Rectificativa por sustitución ──────────────────────────────────────

  group('SP5 — 4. Rectificativa por sustitución', () {
    test(
      'original status = corrected, rectificativa is R5 with series RA, '
      'hash chain intact',
      () async {
        // 1. Issue an F2 invoice.
        final saleResult = await processSaleUseCase(
          ProcessSaleParams(
            lineItems: [_haircut],
            invoiceType: InvoiceType.f2,
            payments: [
              PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(25)),
            ],
          ),
        );
        final original = _unwrap(saleResult, 'processSale').invoice;

        // 2. Issue rectificativa por sustitución.
        final rectResult = await issueRectificativaUseCase(
          IssueRectificativaParams(
            originalInvoiceId: original.id,
            correctionMethod: CorrectionMethod.sustitution,
            lineItems: [
              InvoiceLineItem(
                description: 'Haircut (corrected)',
                quantity: 1,
                unitPrice: Money.fromTrusted(30),
                ivaType: IvaType.general,
              ),
            ],
            payments: [
              PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(30)),
            ],
          ),
        );

        expect(
          rectResult.isRight(),
          true,
          reason: rectResult.fold((f) => f.toString(), (_) => 'ok'),
        );

        final rectificativa = _unwrap(rectResult, 'issueRectificativa');

        // Original is now corrected.
        expect(
          rectificativa.originalInvoice.status,
          InvoiceStatus.corrected,
        );

        // Rectificativa is R5 (F2 → R5).
        expect(rectificativa.rectificativa.invoiceType, InvoiceType.r5);

        // Series = "R" + original prefix.
        expect(
          rectificativa.rectificativa.seriesPrefix,
          InvoiceSeries.fromTrusted('R${original.seriesPrefix.value}'),
        );

        // Links back to original.
        expect(
          rectificativa.rectificativa.rectifiedInvoiceId,
          original.id,
        );
        expect(
          rectificativa.rectificativa.correctionMethod,
          CorrectionMethod.sustitution,
        );

        // Hash chain for the RA series is valid.
        final chainResult = await verifyHashChainUseCase.verify(
          rectificativa.rectificativa.seriesPrefix,
        );
        final chain = _unwrap(chainResult, 'verifyChain');

        expect(chain.isValid, true);
        expect(chain.totalLinks, greaterThanOrEqualTo(1));
      },
    );
  });

  // ─── 5. Rectificativa por diferencias ──────────────────────────────────────

  group('SP5 — 5. Rectificativa por diferencias', () {
    test(
      'rectificativa has negative total, R5 type, hash chain intact',
      () async {
        // 1. Issue an F2 invoice.
        final saleResult = await processSaleUseCase(
          ProcessSaleParams(
            lineItems: [_haircut],
            invoiceType: InvoiceType.f2,
            payments: [
              PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(25)),
            ],
          ),
        );
        final original = _unwrap(saleResult, 'processSale').invoice;

        // 2. Issue rectificativa por diferencias with a negative line item
        //    (full refund of 25€).
        final rectResult = await issueRectificativaUseCase(
          IssueRectificativaParams(
            originalInvoiceId: original.id,
            correctionMethod: CorrectionMethod.diferencias,
            lineItems: [
              InvoiceLineItem(
                description: 'Haircut (diferencias)',
                quantity: 1,
                unitPrice: Money.fromTrusted(-25),
                ivaType: IvaType.general,
              ),
            ],
            payments: const [],
          ),
        );

        expect(
          rectResult.isRight(),
          true,
          reason: rectResult.fold((f) => f.toString(), (_) => 'ok'),
        );

        final rectificativa = _unwrap(rectResult, 'issueRectificativa');

        // Negative total (refund).
        expect(rectificativa.rectificativa.totalAmount.value, lessThan(0));

        // R5 type (F2 → R5).
        expect(rectificativa.rectificativa.invoiceType, InvoiceType.r5);

        // Correction method is diferencias.
        expect(
          rectificativa.rectificativa.correctionMethod,
          CorrectionMethod.diferencias,
        );

        // Hash chain for the RA series is valid.
        final chainResult = await verifyHashChainUseCase.verify(
          rectificativa.rectificativa.seriesPrefix,
        );
        final chain = _unwrap(chainResult, 'verifyChain');

        expect(chain.isValid, true);
      },
    );
  });

  // ─── 6. R5 limit enforcement (> 3000€) ─────────────────────────────────────

  group('SP5 — 6. R5 limit enforcement', () {
    test(
      'rectificativa sustitución > 3000€ returns specific ValidationFailure',
      () async {
        // 1. Issue a valid F2 invoice (under 3000€).
        final saleResult = await processSaleUseCase(
          ProcessSaleParams(
            lineItems: [_haircut],
            invoiceType: InvoiceType.f2,
            payments: [
              PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(25)),
            ],
          ),
        );
        final original = _unwrap(saleResult, 'processSale').invoice;

        // 2. Attempt rectificativa por sustitución with total > 3000€.
        final rectResult = await issueRectificativaUseCase(
          IssueRectificativaParams(
            originalInvoiceId: original.id,
            correctionMethod: CorrectionMethod.sustitution,
            lineItems: [_expensiveService],
            payments: [
              PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(3500)),
            ],
          ),
        );

        // Must fail with a ValidationFailure.
        expect(rectResult.isLeft(), true);

        final failure =
            rectResult.getLeft().getOrElse(() => throw Exception());
        expect(failure, isA<ValidationFailure>());

        expect(
          (failure as ValidationFailure).code,
          IssueRectificativaValidationError.r5ExceedsLimit,
        );
      },
    );

    test(
      'ProcessSaleUseCase blocks issuing an F2 invoice > 3000€',
      () async {
        final result = await processSaleUseCase(
          ProcessSaleParams(
            lineItems: [_expensiveService],
            invoiceType: InvoiceType.f2,
            payments: [
              PaymentEntry(method: PaymentMethod.cash, amount: Money.fromTrusted(3500)),
            ],
          ),
        );

        expect(result.isLeft(), true);

        final failure =
            result.getLeft().getOrElse(() => throw Exception());
        expect(failure, isA<ValidationFailure>());
      },
    );
  });
}
