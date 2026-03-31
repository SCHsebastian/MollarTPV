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
  late IssueRectificativaUseCase useCase;
  late MockInvoiceRepository mockInvoiceRepo;
  late MockBusinessConfigRepository mockConfigRepo;
  late MockEventBus mockEventBus;

  setUpAll(() {
    registerFallbackValue(CorrectionMethod.diferencias);
    registerFallbackValue(InvoiceType.f2);
    registerFallbackValue(<InvoiceLineItem>[]);
    registerFallbackValue(<PaymentEntry>[]);
    registerFallbackValue(<TaxBreakdown>[]);
    registerFallbackValue(InvoiceSeries.fromTrusted('A'));
    registerFallbackValue(Money.fromTrusted(0));
    registerFallbackValue(
      RectificativaIssued(
        rectificativaId: '',
        originalInvoiceId: '',
        correctionMethod: '',
      ),
    );
  });

  setUp(() {
    mockInvoiceRepo = MockInvoiceRepository();
    mockConfigRepo = MockBusinessConfigRepository();
    mockEventBus = MockEventBus();
    useCase = IssueRectificativaUseCase(
      invoiceRepository: mockInvoiceRepo,
      businessConfigRepository: mockConfigRepo,
      eventBus: mockEventBus,
    );

    when(() => mockEventBus.publish(any())).thenAnswer((_) async {});
  });

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Stubs the happy-path chain after the original invoice is returned.
  void stubHappyPath({
    required Invoice original,
    required RectificativaResult result,
    String seriesPrefix = 'RA',
  }) {
    when(() => mockInvoiceRepo.getInvoiceById(original.id))
        .thenAnswer((_) async => Right(original));
    when(() => mockConfigRepo.getConfig())
        .thenAnswer((_) async => Right(_sampleConfig()));
    when(() => mockInvoiceRepo
            .getLastInvoiceTimestamp(InvoiceSeries.fromTrusted(seriesPrefix)))
        .thenAnswer((_) async => const Right(null));
    when(() => mockInvoiceRepo.issueRectificativa(
          originalInvoiceId: any(named: 'originalInvoiceId'),
          correctionMethod: any(named: 'correctionMethod'),
          rectificativaType: any(named: 'rectificativaType'),
          lineItems: any(named: 'lineItems'),
          payments: any(named: 'payments'),
          seriesPrefix: any(named: 'seriesPrefix'),
          taxBreakdowns: any(named: 'taxBreakdowns'),
          totalAmount: any(named: 'totalAmount'),
          totalTax: any(named: 'totalTax'),
          nif: any(named: 'nif'),
          generatedAt: any(named: 'generatedAt'),
          clientId: any(named: 'clientId'),
        )).thenAnswer((_) async => Right(result));
  }

  group('IssueRectificativaUseCase — type auto-detection', () {
    test('F2 original → auto-detects R5 rectificativa type', () async {
      final original = _f2Invoice();
      final rectResult = RectificativaResult(
        rectificativa: _r5Invoice(),
        originalInvoice: original.copyWith(status: InvoiceStatus.corrected),
      );

      stubHappyPath(original: original, result: rectResult, seriesPrefix: 'RA');

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isRight(), true);
      final captured = verify(() => mockInvoiceRepo.issueRectificativa(
            originalInvoiceId: any(named: 'originalInvoiceId'),
            correctionMethod: any(named: 'correctionMethod'),
            rectificativaType: captureAny(named: 'rectificativaType'),
            lineItems: any(named: 'lineItems'),
            payments: any(named: 'payments'),
            seriesPrefix: any(named: 'seriesPrefix'),
            taxBreakdowns: any(named: 'taxBreakdowns'),
            totalAmount: any(named: 'totalAmount'),
            totalTax: any(named: 'totalTax'),
            nif: any(named: 'nif'),
            generatedAt: any(named: 'generatedAt'),
            clientId: any(named: 'clientId'),
          )).captured;
      expect(captured.single, InvoiceType.r5);
    });

    test('F1 original → auto-detects R1 rectificativa type', () async {
      final original = _f1Invoice();
      final rectResult = RectificativaResult(
        rectificativa: _r1Invoice(),
        originalInvoice: original.copyWith(status: InvoiceStatus.corrected),
      );

      stubHappyPath(
        original: original,
        result: rectResult,
        seriesPrefix: 'RA',
      );

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
        clientId: 'c1',
      );

      final result = await useCase(params);

      expect(result.isRight(), true);
      final captured = verify(() => mockInvoiceRepo.issueRectificativa(
            originalInvoiceId: any(named: 'originalInvoiceId'),
            correctionMethod: any(named: 'correctionMethod'),
            rectificativaType: captureAny(named: 'rectificativaType'),
            lineItems: any(named: 'lineItems'),
            payments: any(named: 'payments'),
            seriesPrefix: any(named: 'seriesPrefix'),
            taxBreakdowns: any(named: 'taxBreakdowns'),
            totalAmount: any(named: 'totalAmount'),
            totalTax: any(named: 'totalTax'),
            nif: any(named: 'nif'),
            generatedAt: any(named: 'generatedAt'),
            clientId: any(named: 'clientId'),
          )).captured;
      expect(captured.single, InvoiceType.r1);
    });
  });

  group('IssueRectificativaUseCase — series prefix derivation', () {
    test('series prefix is "R" + original prefix ("A" → "RA")', () async {
      final original = _f2Invoice(seriesPrefix: 'A');
      final rectResult = RectificativaResult(
        rectificativa: _r5Invoice(seriesPrefix: 'RA'),
        originalInvoice: original.copyWith(status: InvoiceStatus.corrected),
      );

      stubHappyPath(original: original, result: rectResult, seriesPrefix: 'RA');

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      await useCase(params);

      final captured = verify(() => mockInvoiceRepo.issueRectificativa(
            originalInvoiceId: any(named: 'originalInvoiceId'),
            correctionMethod: any(named: 'correctionMethod'),
            rectificativaType: any(named: 'rectificativaType'),
            lineItems: any(named: 'lineItems'),
            payments: any(named: 'payments'),
            seriesPrefix: captureAny(named: 'seriesPrefix'),
            taxBreakdowns: any(named: 'taxBreakdowns'),
            totalAmount: any(named: 'totalAmount'),
            totalTax: any(named: 'totalTax'),
            nif: any(named: 'nif'),
            generatedAt: any(named: 'generatedAt'),
            clientId: any(named: 'clientId'),
          )).captured;
      expect(captured.single, InvoiceSeries.fromTrusted('RA'));
    });

    test('series prefix "B" → "RB"', () async {
      final original = _f2Invoice(seriesPrefix: 'B');
      final rectResult = RectificativaResult(
        rectificativa: _r5Invoice(seriesPrefix: 'RB'),
        originalInvoice: original.copyWith(status: InvoiceStatus.corrected),
      );

      when(() => mockInvoiceRepo.getInvoiceById(original.id))
          .thenAnswer((_) async => Right(original));
      when(() => mockConfigRepo.getConfig())
          .thenAnswer((_) async => Right(_sampleConfig()));
      when(() => mockInvoiceRepo
              .getLastInvoiceTimestamp(InvoiceSeries.fromTrusted('RB')))
          .thenAnswer((_) async => const Right(null));
      when(() => mockInvoiceRepo.issueRectificativa(
            originalInvoiceId: any(named: 'originalInvoiceId'),
            correctionMethod: any(named: 'correctionMethod'),
            rectificativaType: any(named: 'rectificativaType'),
            lineItems: any(named: 'lineItems'),
            payments: any(named: 'payments'),
            seriesPrefix: any(named: 'seriesPrefix'),
            taxBreakdowns: any(named: 'taxBreakdowns'),
            totalAmount: any(named: 'totalAmount'),
            totalTax: any(named: 'totalTax'),
            nif: any(named: 'nif'),
            generatedAt: any(named: 'generatedAt'),
            clientId: any(named: 'clientId'),
          )).thenAnswer((_) async => Right(rectResult));

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      await useCase(params);

      final captured = verify(() => mockInvoiceRepo.issueRectificativa(
            originalInvoiceId: any(named: 'originalInvoiceId'),
            correctionMethod: any(named: 'correctionMethod'),
            rectificativaType: any(named: 'rectificativaType'),
            lineItems: any(named: 'lineItems'),
            payments: any(named: 'payments'),
            seriesPrefix: captureAny(named: 'seriesPrefix'),
            taxBreakdowns: any(named: 'taxBreakdowns'),
            totalAmount: any(named: 'totalAmount'),
            totalTax: any(named: 'totalTax'),
            nif: any(named: 'nif'),
            generatedAt: any(named: 'generatedAt'),
            clientId: any(named: 'clientId'),
          )).captured;
      expect(captured.single, InvoiceSeries.fromTrusted('RB'));
    });
  });

  group('IssueRectificativaUseCase — status validation', () {
    test('returns ValidationFailure when original invoice is not paid',
        () async {
      when(() => mockInvoiceRepo.getInvoiceById('inv-1'))
          .thenAnswer((_) async => Right(
                _f2Invoice(status: InvoiceStatus.issued),
              ));

      final params = IssueRectificativaParams(
        originalInvoiceId: 'inv-1',
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
      verifyNever(() => mockConfigRepo.getConfig());
      verifyNever(() => mockEventBus.publish(any()));
    });

    test('returns ValidationFailure when original invoice is annulled',
        () async {
      when(() => mockInvoiceRepo.getInvoiceById('inv-1'))
          .thenAnswer((_) async => Right(
                _f2Invoice(status: InvoiceStatus.annulled),
              ));

      final params = IssueRectificativaParams(
        originalInvoiceId: 'inv-1',
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('returns ValidationFailure when original invoice is already corrected',
        () async {
      when(() => mockInvoiceRepo.getInvoiceById('inv-1'))
          .thenAnswer((_) async => Right(
                _f2Invoice(status: InvoiceStatus.corrected),
              ));

      final params = IssueRectificativaParams(
        originalInvoiceId: 'inv-1',
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
    });
  });

  group('IssueRectificativaUseCase — R5 sustitución limit', () {
    test(
        'R5 sustitución exceeding €3,000 returns specific ValidationFailure',
        () async {
      // F2 original → R5 type; line items total > 3000 with sustitución
      final original = _f2Invoice();
      when(() => mockInvoiceRepo.getInvoiceById(original.id))
          .thenAnswer((_) async => Right(original));

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.sustitution,
        lineItems: _singleLineItem(unitPrice: 3001),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isLeft(), true);
      result.fold(
        (f) {
          expect(f, isA<ValidationFailure>());
          expect(
            (f as ValidationFailure).code,
            IssueRectificativaValidationError.r5ExceedsLimit,
          );
        },
        (_) => fail('Expected failure'),
      );
      verifyNever(() => mockConfigRepo.getConfig());
    });

    test('R5 sustitución at exactly €3,000 passes the limit check', () async {
      final original = _f2Invoice();
      final rectResult = RectificativaResult(
        rectificativa: _r5Invoice(),
        originalInvoice: original.copyWith(status: InvoiceStatus.corrected),
      );

      stubHappyPath(original: original, result: rectResult);

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.sustitution,
        lineItems: _singleLineItem(unitPrice: 3000),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isRight(), true);
    });

    test('R5 diferencias with total > €3,000 is allowed', () async {
      // diferencias mode (e.g., adjustment) is not subject to the R5 limit
      final original = _f2Invoice();
      final rectResult = RectificativaResult(
        rectificativa: _r5Invoice(),
        originalInvoice: original.copyWith(status: InvoiceStatus.corrected),
      );

      stubHappyPath(original: original, result: rectResult);

      // Positive total > 3000 with diferencias — no limit applies
      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: 3500),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isRight(), true);
    });
  });

  group('IssueRectificativaUseCase — R1 requires clientId', () {
    test('R1 without clientId returns ValidationFailure', () async {
      final original = _f1Invoice();
      when(() => mockInvoiceRepo.getInvoiceById(original.id))
          .thenAnswer((_) async => Right(original));

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
        clientId: null, // missing
      );

      final result = await useCase(params);

      expect(result.isLeft(), true);
      result.fold(
        (f) {
          expect(f, isA<ValidationFailure>());
          expect(
            (f as ValidationFailure).code,
            IssueRectificativaValidationError.r1RequiresClient,
          );
        },
        (_) => fail('Expected failure'),
      );
      verifyNever(() => mockConfigRepo.getConfig());
    });

    test('R1 with clientId passes the client check', () async {
      final original = _f1Invoice();
      final rectResult = RectificativaResult(
        rectificativa: _r1Invoice(),
        originalInvoice: original.copyWith(status: InvoiceStatus.corrected),
      );

      stubHappyPath(original: original, result: rectResult);

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
        clientId: 'c1',
      );

      final result = await useCase(params);

      expect(result.isRight(), true);
    });
  });

  group('IssueRectificativaUseCase — sustitución total validation', () {
    test('sustitución with zero total returns ValidationFailure', () async {
      final original = _f2Invoice();
      when(() => mockInvoiceRepo.getInvoiceById(original.id))
          .thenAnswer((_) async => Right(original));

      // Empty line items → totalAmount = 0
      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.sustitution,
        lineItems: const [],
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isLeft(), true);
      result.fold(
        (f) {
          expect(f, isA<ValidationFailure>());
          expect(
            (f as ValidationFailure).code,
            IssueRectificativaValidationError.substitutionMustHavePositiveTotal,
          );
        },
        (_) => fail('Expected failure'),
      );
    });

    test('sustitución with positive total passes', () async {
      final original = _f2Invoice();
      final rectResult = RectificativaResult(
        rectificativa: _r5Invoice(),
        originalInvoice: original.copyWith(status: InvoiceStatus.corrected),
      );

      stubHappyPath(original: original, result: rectResult);

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.sustitution,
        lineItems: _singleLineItem(unitPrice: 25),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isRight(), true);
    });

    test('diferencias allows negative total (negative quantity line items)',
        () async {
      final original = _f2Invoice();
      final rectResult = RectificativaResult(
        rectificativa: _r5Invoice(),
        originalInvoice: original.copyWith(status: InvoiceStatus.corrected),
      );

      stubHappyPath(original: original, result: rectResult);

      // Negative quantity → negative totalAmount — valid for diferencias
      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: [
          InvoiceLineItem(
            description: 'Refund haircut',
            quantity: -1,
            unitPrice: Money.fromTrusted(25),
            ivaType: IvaType.general,
          ),
        ],
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isRight(), true);
    });
  });

  group('IssueRectificativaUseCase — business config', () {
    test('returns ValidationFailure when business config is null', () async {
      final original = _f2Invoice();
      when(() => mockInvoiceRepo.getInvoiceById(original.id))
          .thenAnswer((_) async => Right(original));
      when(() => mockConfigRepo.getConfig())
          .thenAnswer((_) async => const Right(null));

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('passes NIF from business config to repository', () async {
      final original = _f2Invoice();
      final rectResult = RectificativaResult(
        rectificativa: _r5Invoice(),
        originalInvoice: original.copyWith(status: InvoiceStatus.corrected),
      );

      stubHappyPath(original: original, result: rectResult);

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      await useCase(params);

      final captured = verify(() => mockInvoiceRepo.issueRectificativa(
            originalInvoiceId: any(named: 'originalInvoiceId'),
            correctionMethod: any(named: 'correctionMethod'),
            rectificativaType: any(named: 'rectificativaType'),
            lineItems: any(named: 'lineItems'),
            payments: any(named: 'payments'),
            seriesPrefix: any(named: 'seriesPrefix'),
            taxBreakdowns: any(named: 'taxBreakdowns'),
            totalAmount: any(named: 'totalAmount'),
            totalTax: any(named: 'totalTax'),
            nif: captureAny(named: 'nif'),
            generatedAt: any(named: 'generatedAt'),
            clientId: any(named: 'clientId'),
          )).captured;
      expect(captured.single, '12345678Z');
    });
  });

  group('IssueRectificativaUseCase — clock guard', () {
    test('returns ValidationFailure when system clock is behind last timestamp',
        () async {
      final futureTs = DateTime.now().add(const Duration(hours: 1));
      final original = _f2Invoice();

      when(() => mockInvoiceRepo.getInvoiceById(original.id))
          .thenAnswer((_) async => Right(original));
      when(() => mockConfigRepo.getConfig())
          .thenAnswer((_) async => Right(_sampleConfig()));
      when(() => mockInvoiceRepo
              .getLastInvoiceTimestamp(InvoiceSeries.fromTrusted('RA')))
          .thenAnswer((_) async => Right(futureTs));

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected failure'),
      );
    });

    test('clock guard passes when last timestamp is null', () async {
      final original = _f2Invoice();
      final rectResult = RectificativaResult(
        rectificativa: _r5Invoice(),
        originalInvoice: original.copyWith(status: InvoiceStatus.corrected),
      );

      stubHappyPath(original: original, result: rectResult);

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isRight(), true);
    });
  });

  group('IssueRectificativaUseCase — delegation', () {
    test('delegates to repository with correct originalInvoiceId', () async {
      final original = _f2Invoice();
      final rectResult = RectificativaResult(
        rectificativa: _r5Invoice(),
        originalInvoice: original.copyWith(status: InvoiceStatus.corrected),
      );

      stubHappyPath(original: original, result: rectResult);

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isRight(), true);
      verify(() => mockInvoiceRepo.issueRectificativa(
            originalInvoiceId: original.id,
            correctionMethod: CorrectionMethod.diferencias,
            rectificativaType: any(named: 'rectificativaType'),
            lineItems: any(named: 'lineItems'),
            payments: any(named: 'payments'),
            seriesPrefix: any(named: 'seriesPrefix'),
            taxBreakdowns: any(named: 'taxBreakdowns'),
            totalAmount: any(named: 'totalAmount'),
            totalTax: any(named: 'totalTax'),
            nif: any(named: 'nif'),
            generatedAt: any(named: 'generatedAt'),
            clientId: any(named: 'clientId'),
          )).called(1);
    });

    test('returns repository result on success', () async {
      final original = _f2Invoice();
      final rectificativa = _r5Invoice();
      final correctedOriginal =
          original.copyWith(status: InvoiceStatus.corrected);
      final rectResult = RectificativaResult(
        rectificativa: rectificativa,
        originalInvoice: correctedOriginal,
      );

      stubHappyPath(original: original, result: rectResult);

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isRight(), true);
      result.fold(
        (_) => fail('Expected success'),
        (res) {
          expect(res.rectificativa.invoiceType, InvoiceType.r5);
          expect(res.originalInvoice.status, InvoiceStatus.corrected);
        },
      );
      verify(() => mockEventBus.publish(any(that: isA<RectificativaIssued>())))
          .called(1);
    });

    test('propagates repository Failure on error', () async {
      final original = _f2Invoice();

      when(() => mockInvoiceRepo.getInvoiceById(original.id))
          .thenAnswer((_) async => Right(original));
      when(() => mockConfigRepo.getConfig())
          .thenAnswer((_) async => Right(_sampleConfig()));
      when(() => mockInvoiceRepo
              .getLastInvoiceTimestamp(InvoiceSeries.fromTrusted('RA')))
          .thenAnswer((_) async => const Right(null));
      when(() => mockInvoiceRepo.issueRectificativa(
            originalInvoiceId: any(named: 'originalInvoiceId'),
            correctionMethod: any(named: 'correctionMethod'),
            rectificativaType: any(named: 'rectificativaType'),
            lineItems: any(named: 'lineItems'),
            payments: any(named: 'payments'),
            seriesPrefix: any(named: 'seriesPrefix'),
            taxBreakdowns: any(named: 'taxBreakdowns'),
            totalAmount: any(named: 'totalAmount'),
            totalTax: any(named: 'totalTax'),
            nif: any(named: 'nif'),
            generatedAt: any(named: 'generatedAt'),
            clientId: any(named: 'clientId'),
          )).thenAnswer(
              (_) async => const Left(CacheFailure('DB write failed')));

      final params = IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: CorrectionMethod.diferencias,
        lineItems: _singleLineItem(unitPrice: -10),
        payments: const [],
      );

      final result = await useCase(params);

      expect(result.isLeft(), true);
      result.fold(
        (f) => expect(f, isA<CacheFailure>()),
        (_) => fail('Expected failure'),
      );
      verifyNever(() => mockEventBus.publish(any()));
    });
  });
}

// ---------------------------------------------------------------------------
// Fixture builders
// ---------------------------------------------------------------------------

Invoice _f2Invoice({
  String id = 'inv-1',
  String seriesPrefix = 'A',
  InvoiceStatus status = InvoiceStatus.paid,
}) =>
    Invoice(
      id: id,
      seriesPrefix: InvoiceSeries.fromTrusted(seriesPrefix),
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

Invoice _f1Invoice({
  String id = 'inv-2',
  String seriesPrefix = 'A',
  InvoiceStatus status = InvoiceStatus.paid,
}) =>
    Invoice(
      id: id,
      seriesPrefix: InvoiceSeries.fromTrusted(seriesPrefix),
      sequentialNumber: 2,
      invoiceType: InvoiceType.f1,
      clientId: 'c1',
      lineItems: [
        InvoiceLineItem(
          description: 'Service',
          quantity: 1,
          unitPrice: Money.fromTrusted(100),
          ivaType: IvaType.general,
        ),
      ],
      taxBreakdowns: [
        TaxBreakdown(
          ivaType: IvaType.general,
          tipoImpositivo: 21,
          baseImponible: Money.fromTrusted(82.64),
          cuotaIva: Money.fromTrusted(17.36),
        ),
      ],
      totalAmount: Money.fromTrusted(100),
      totalTax: Money.fromTrusted(17.36),
      issuedAt: DateTime(2026, 3, 24),
      generatedAt: DateTime(2026, 3, 24),
      status: status,
    );

Invoice _r5Invoice({String seriesPrefix = 'RA'}) => Invoice(
      id: 'rect-1',
      seriesPrefix: InvoiceSeries.fromTrusted(seriesPrefix),
      sequentialNumber: 1,
      invoiceType: InvoiceType.r5,
      rectifiedInvoiceId: 'inv-1',
      correctionMethod: CorrectionMethod.diferencias,
      lineItems: [
        InvoiceLineItem(
          description: 'Refund haircut',
          quantity: -1,
          unitPrice: Money.fromTrusted(25),
          ivaType: IvaType.general,
        ),
      ],
      taxBreakdowns: [
        TaxBreakdown(
          ivaType: IvaType.general,
          tipoImpositivo: 21,
          baseImponible: Money.fromTrusted(-20.66),
          cuotaIva: Money.fromTrusted(-4.34),
        ),
      ],
      totalAmount: Money.fromTrusted(-25),
      totalTax: Money.fromTrusted(-4.34),
      issuedAt: DateTime(2026, 3, 24),
      generatedAt: DateTime(2026, 3, 24),
      status: InvoiceStatus.issued,
    );

Invoice _r1Invoice({String seriesPrefix = 'RA'}) => Invoice(
      id: 'rect-2',
      seriesPrefix: InvoiceSeries.fromTrusted(seriesPrefix),
      sequentialNumber: 1,
      invoiceType: InvoiceType.r1,
      clientId: 'c1',
      rectifiedInvoiceId: 'inv-2',
      correctionMethod: CorrectionMethod.diferencias,
      lineItems: [
        InvoiceLineItem(
          description: 'Refund service',
          quantity: -1,
          unitPrice: Money.fromTrusted(100),
          ivaType: IvaType.general,
        ),
      ],
      taxBreakdowns: [
        TaxBreakdown(
          ivaType: IvaType.general,
          tipoImpositivo: 21,
          baseImponible: Money.fromTrusted(-82.64),
          cuotaIva: Money.fromTrusted(-17.36),
        ),
      ],
      totalAmount: Money.fromTrusted(-100),
      totalTax: Money.fromTrusted(-17.36),
      issuedAt: DateTime(2026, 3, 24),
      generatedAt: DateTime(2026, 3, 24),
      status: InvoiceStatus.issued,
    );

List<InvoiceLineItem> _singleLineItem({required double unitPrice}) => [
      InvoiceLineItem(
        description: 'Item',
        quantity: 1,
        unitPrice: Money.fromTrusted(unitPrice),
        ivaType: IvaType.general,
      ),
    ];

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
