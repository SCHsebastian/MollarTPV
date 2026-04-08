import 'package:bloc_test/bloc_test.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_event.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockGetInvoiceUseCase extends Mock implements GetInvoiceUseCase {}

class MockVoidInvoiceUseCase extends Mock implements VoidInvoiceUseCase {}

class MockExportInvoiceUseCase extends Mock implements ExportInvoiceUseCase {}

class MockBusinessConfigRepository extends Mock
    implements BusinessConfigRepository {}

void main() {
  late MockGetInvoiceUseCase mockGetInvoice;
  late MockVoidInvoiceUseCase mockVoidInvoice;
  late MockExportInvoiceUseCase mockExportInvoice;
  late MockBusinessConfigRepository mockConfigRepo;

  final testInvoice = Invoice(
    id: 'inv-1',
    seriesPrefix: InvoiceSeries.fromTrusted('A'),
    sequentialNumber: 1,
    invoiceType: InvoiceType.f2,
    lineItems: const [],
    taxBreakdowns: const [],
    totalAmount: Money.fromTrusted(10),
    totalTax: Money.fromTrusted(1),
    issuedAt: DateTime(2024),
    generatedAt: DateTime(2024),
    status: InvoiceStatus.paid,
  );

  setUp(() {
    mockGetInvoice = MockGetInvoiceUseCase();
    mockVoidInvoice = MockVoidInvoiceUseCase();
    mockExportInvoice = MockExportInvoiceUseCase();
    mockConfigRepo = MockBusinessConfigRepository();
    registerFallbackValue('');
  });

  InvoiceDetailBloc buildBloc() => InvoiceDetailBloc(
        getInvoice: mockGetInvoice,
        voidInvoice: mockVoidInvoice,
        exportInvoice: mockExportInvoice,
        configRepository: mockConfigRepo,
      );

  // ---------------------------------------------------------------------------
  // FetchInvoiceEvent
  // ---------------------------------------------------------------------------
  group('FetchInvoiceEvent', () {
    blocTest<InvoiceDetailBloc, InvoiceDetailState>(
      'emits [loading, success] with invoice and nif from config',
      setUp: () {
        when(() => mockGetInvoice(any()))
            .thenAnswer((_) async => Right(testInvoice));
        when(() => mockConfigRepo.getConfig())
            .thenAnswer((_) async => const Right(null));
      },
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const InvoiceDetailEvent.fetchInvoice('inv-1')),
      expect: () => [
        const InvoiceDetailState(
          status: InvoiceDetailStatus.loading,
        ),
        InvoiceDetailState(
          status: InvoiceDetailStatus.success,
          invoice: testInvoice,
        ),
      ],
      verify: (_) {
        verify(() => mockGetInvoice('inv-1')).called(1);
        verify(() => mockConfigRepo.getConfig()).called(1);
      },
    );

    blocTest<InvoiceDetailBloc, InvoiceDetailState>(
      'emits [loading, failure] when getInvoice fails',
      setUp: () {
        when(() => mockGetInvoice(any())).thenAnswer(
          (_) async => const Left(CacheFailure('not found')),
        );
      },
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const InvoiceDetailEvent.fetchInvoice('inv-1')),
      expect: () => [
        const InvoiceDetailState(
          status: InvoiceDetailStatus.loading,
        ),
        const InvoiceDetailState(
          status: InvoiceDetailStatus.failure,
          error: CacheFailure('not found'),
        ),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // ExportToPdfEvent
  // ---------------------------------------------------------------------------
  group('ExportToPdfEvent', () {
    blocTest<InvoiceDetailBloc, InvoiceDetailState>(
      'emits [inProgress, success] when export succeeds',
      setUp: () {
        when(() => mockExportInvoice(any()))
            .thenAnswer((_) async => const Right('/tmp/invoice.pdf'));
      },
      build: buildBloc,
      seed: () => InvoiceDetailState(
        status: InvoiceDetailStatus.success,
        invoice: testInvoice,
      ),
      act: (bloc) => bloc.add(const InvoiceDetailEvent.exportToPdf()),
      expect: () => [
        InvoiceDetailState(
          status: InvoiceDetailStatus.success,
          invoice: testInvoice,
          actionStatus: ActionStatus.inProgress,
        ),
        InvoiceDetailState(
          status: InvoiceDetailStatus.success,
          invoice: testInvoice,
          actionStatus: ActionStatus.success,
          actionMessage: 'Invoice exported to /tmp/invoice.pdf',
        ),
      ],
    );

    blocTest<InvoiceDetailBloc, InvoiceDetailState>(
      'emits [inProgress, failure] when export fails',
      setUp: () {
        when(() => mockExportInvoice(any())).thenAnswer(
          (_) async => const Left(CacheFailure('export error')),
        );
      },
      build: buildBloc,
      seed: () => InvoiceDetailState(
        status: InvoiceDetailStatus.success,
        invoice: testInvoice,
      ),
      act: (bloc) => bloc.add(const InvoiceDetailEvent.exportToPdf()),
      expect: () => [
        InvoiceDetailState(
          status: InvoiceDetailStatus.success,
          invoice: testInvoice,
          actionStatus: ActionStatus.inProgress,
        ),
        InvoiceDetailState(
          status: InvoiceDetailStatus.failure,
          invoice: testInvoice,
          error: const CacheFailure('export error'),
        ),
      ],
    );

    blocTest<InvoiceDetailBloc, InvoiceDetailState>(
      'does nothing when not in success state',
      build: buildBloc,
      // initial state is InvoiceDetailStatus.initial
      act: (bloc) => bloc.add(const InvoiceDetailEvent.exportToPdf()),
      expect: () => <InvoiceDetailState>[],
      verify: (_) => verifyNever(() => mockExportInvoice(any())),
    );
  });

  // ---------------------------------------------------------------------------
  // ReprintReceiptEvent
  // ---------------------------------------------------------------------------
  group('ReprintReceiptEvent', () {
    blocTest<InvoiceDetailBloc, InvoiceDetailState>(
      'emits [inProgress, success] with receipt path message',
      setUp: () {
        when(() => mockExportInvoice(any()))
            .thenAnswer((_) async => const Right('/tmp/receipt.pdf'));
      },
      build: buildBloc,
      seed: () => InvoiceDetailState(
        status: InvoiceDetailStatus.success,
        invoice: testInvoice,
      ),
      act: (bloc) => bloc.add(const InvoiceDetailEvent.reprintReceipt()),
      expect: () => [
        InvoiceDetailState(
          status: InvoiceDetailStatus.success,
          invoice: testInvoice,
          actionStatus: ActionStatus.inProgress,
        ),
        InvoiceDetailState(
          status: InvoiceDetailStatus.success,
          invoice: testInvoice,
          actionStatus: ActionStatus.success,
          actionMessage: 'Receipt ready: /tmp/receipt.pdf',
        ),
      ],
    );
  });
}
