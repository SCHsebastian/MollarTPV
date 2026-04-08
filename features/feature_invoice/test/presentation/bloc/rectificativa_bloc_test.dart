import 'package:bloc_test/bloc_test.dart';
import 'package:feature_invoice/src/presentation/bloc/rectificativa_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/rectificativa_event.dart';
import 'package:feature_invoice/src/presentation/bloc/rectificativa_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockGetInvoiceUseCase extends Mock implements GetInvoiceUseCase {}

class MockIssueRectificativaUseCase extends Mock
    implements IssueRectificativaUseCase {}

void main() {
  late MockGetInvoiceUseCase mockGetInvoice;
  late MockIssueRectificativaUseCase mockIssueRectificativa;

  final testInvoice = Invoice(
    id: 'inv-1',
    seriesPrefix: InvoiceSeries.fromTrusted('A'),
    sequentialNumber: 1,
    invoiceType: InvoiceType.f2,
    lineItems: [
      InvoiceLineItem(
        description: 'Haircut',
        quantity: 1,
        unitPrice: Money.fromTrusted(20),
        ivaType: IvaType.general,
      ),
    ],
    taxBreakdowns: const [],
    totalAmount: Money.fromTrusted(24.2),
    totalTax: Money.fromTrusted(4.2),
    issuedAt: DateTime(2024),
    generatedAt: DateTime(2024),
    status: InvoiceStatus.paid,
  );

  final rectificativaInvoice = Invoice(
    id: 'rect-1',
    seriesPrefix: InvoiceSeries.fromTrusted('RA'),
    sequentialNumber: 1,
    invoiceType: InvoiceType.r5,
    rectifiedInvoiceId: 'inv-1',
    correctionMethod: CorrectionMethod.sustitution,
    lineItems: testInvoice.lineItems,
    taxBreakdowns: const [],
    totalAmount: Money.fromTrusted(24.2),
    totalTax: Money.fromTrusted(4.2),
    issuedAt: DateTime(2024, 1, 2),
    generatedAt: DateTime(2024, 1, 2),
    status: InvoiceStatus.paid,
  );

  setUp(() {
    mockGetInvoice = MockGetInvoiceUseCase();
    mockIssueRectificativa = MockIssueRectificativaUseCase();
    registerFallbackValue('');
    registerFallbackValue(
      const IssueRectificativaParams(
        originalInvoiceId: '',
        correctionMethod: CorrectionMethod.sustitution,
        lineItems: [],
        payments: [],
      ),
    );
  });

  RectificativaBloc buildBloc() => RectificativaBloc(
        getInvoice: mockGetInvoice,
        issueRectificativa: mockIssueRectificativa,
      );

  // ---------------------------------------------------------------------------
  // RectificativaLoadOriginal
  // ---------------------------------------------------------------------------
  group('RectificativaLoadOriginal', () {
    blocTest<RectificativaBloc, RectificativaState>(
      'emits [loading, chooseMethod] with original invoice on success',
      setUp: () {
        when(() => mockGetInvoice(any()))
            .thenAnswer((_) async => Right(testInvoice));
      },
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const RectificativaEvent.loadOriginal('inv-1')),
      expect: () => [
        const RectificativaState(),
        RectificativaState(
          step: RectificativaStep.chooseMethod,
          original: testInvoice,
        ),
      ],
      verify: (_) => verify(() => mockGetInvoice('inv-1')).called(1),
    );

    blocTest<RectificativaBloc, RectificativaState>(
      'emits [loading, failure] when getInvoice fails',
      setUp: () {
        when(() => mockGetInvoice(any())).thenAnswer(
          (_) async => const Left(CacheFailure('not found')),
        );
      },
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const RectificativaEvent.loadOriginal('inv-1')),
      expect: () => [
        const RectificativaState(),
        const RectificativaState(
          step: RectificativaStep.failure,
          error: CacheFailure('not found'),
        ),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // RectificativaMethodChosen
  // ---------------------------------------------------------------------------
  group('RectificativaMethodChosen', () {
    blocTest<RectificativaBloc, RectificativaState>(
      'sustitution navigates to editItems and copies line items',
      build: buildBloc,
      seed: () => RectificativaState(
        step: RectificativaStep.chooseMethod,
        original: testInvoice,
      ),
      act: (bloc) => bloc.add(
        const RectificativaEvent.methodChosen(CorrectionMethod.sustitution),
      ),
      expect: () => [
        RectificativaState(
          step: RectificativaStep.editItems,
          original: testInvoice,
          method: CorrectionMethod.sustitution,
          lineItems: testInvoice.lineItems,
        ),
      ],
    );

    blocTest<RectificativaBloc, RectificativaState>(
      'diferencias navigates to enterAdjustment',
      build: buildBloc,
      seed: () => RectificativaState(
        step: RectificativaStep.chooseMethod,
        original: testInvoice,
      ),
      act: (bloc) => bloc.add(
        const RectificativaEvent.methodChosen(CorrectionMethod.diferencias),
      ),
      expect: () => [
        RectificativaState(
          step: RectificativaStep.enterAdjustment,
          original: testInvoice,
          method: CorrectionMethod.diferencias,
        ),
      ],
    );

    blocTest<RectificativaBloc, RectificativaState>(
      'does nothing when original is null',
      build: buildBloc,
      // initial state has no original
      act: (bloc) => bloc.add(
        const RectificativaEvent.methodChosen(CorrectionMethod.sustitution),
      ),
      expect: () => <RectificativaState>[],
    );
  });

  // ---------------------------------------------------------------------------
  // RectificativaBackPressed
  // ---------------------------------------------------------------------------
  group('RectificativaBackPressed', () {
    blocTest<RectificativaBloc, RectificativaState>(
      'from editItems goes back to chooseMethod',
      build: buildBloc,
      seed: () => RectificativaState(
        step: RectificativaStep.editItems,
        original: testInvoice,
        method: CorrectionMethod.sustitution,
      ),
      act: (bloc) => bloc.add(const RectificativaEvent.backPressed()),
      expect: () => [
        RectificativaState(
          step: RectificativaStep.chooseMethod,
          original: testInvoice,
          method: CorrectionMethod.sustitution,
        ),
      ],
    );

    blocTest<RectificativaBloc, RectificativaState>(
      'from confirm (sustitution) goes back to editItems',
      build: buildBloc,
      seed: () => RectificativaState(
        step: RectificativaStep.confirm,
        original: testInvoice,
        method: CorrectionMethod.sustitution,
      ),
      act: (bloc) => bloc.add(const RectificativaEvent.backPressed()),
      expect: () => [
        RectificativaState(
          step: RectificativaStep.editItems,
          original: testInvoice,
          method: CorrectionMethod.sustitution,
        ),
      ],
    );

    blocTest<RectificativaBloc, RectificativaState>(
      'does nothing when original is null',
      build: buildBloc,
      act: (bloc) => bloc.add(const RectificativaEvent.backPressed()),
      expect: () => <RectificativaState>[],
    );
  });

  // ---------------------------------------------------------------------------
  // RectificativaConfirmed
  // ---------------------------------------------------------------------------
  group('RectificativaConfirmed', () {
    blocTest<RectificativaBloc, RectificativaState>(
      'emits [processing, success] when issue succeeds',
      setUp: () {
        when(() => mockIssueRectificativa(any())).thenAnswer(
          (_) async => Right(
            RectificativaResult(
              rectificativa: rectificativaInvoice,
              originalInvoice: testInvoice,
            ),
          ),
        );
      },
      build: buildBloc,
      seed: () => RectificativaState(
        step: RectificativaStep.confirm,
        original: testInvoice,
        method: CorrectionMethod.sustitution,
        lineItems: testInvoice.lineItems,
      ),
      act: (bloc) =>
          bloc.add(const RectificativaEvent.confirmed([])),
      expect: () => [
        RectificativaState(
          step: RectificativaStep.processing,
          original: testInvoice,
          method: CorrectionMethod.sustitution,
          lineItems: testInvoice.lineItems,
        ),
        RectificativaState(
          step: RectificativaStep.success,
          original: testInvoice,
          method: CorrectionMethod.sustitution,
          lineItems: testInvoice.lineItems,
          rectificativa: rectificativaInvoice,
        ),
      ],
    );

    blocTest<RectificativaBloc, RectificativaState>(
      'emits [processing, failure] when issue fails',
      setUp: () {
        when(() => mockIssueRectificativa(any())).thenAnswer(
          (_) async =>
              const Left(CacheFailure('cannot_issue_rectificativa')),
        );
      },
      build: buildBloc,
      seed: () => RectificativaState(
        step: RectificativaStep.confirm,
        original: testInvoice,
        method: CorrectionMethod.sustitution,
        lineItems: testInvoice.lineItems,
      ),
      act: (bloc) =>
          bloc.add(const RectificativaEvent.confirmed([])),
      expect: () => [
        RectificativaState(
          step: RectificativaStep.processing,
          original: testInvoice,
          method: CorrectionMethod.sustitution,
          lineItems: testInvoice.lineItems,
        ),
        RectificativaState(
          step: RectificativaStep.failure,
          original: testInvoice,
          method: CorrectionMethod.sustitution,
          lineItems: testInvoice.lineItems,
          error: const CacheFailure('cannot_issue_rectificativa'),
        ),
      ],
    );
  });
}
