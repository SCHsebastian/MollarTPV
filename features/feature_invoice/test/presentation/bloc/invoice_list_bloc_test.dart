import 'package:bloc_test/bloc_test.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_bloc.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_event.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockGetInvoicesUseCase extends Mock implements GetInvoicesUseCase {}

void main() {
  late MockGetInvoicesUseCase mockGetInvoices;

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
    mockGetInvoices = MockGetInvoicesUseCase();
    registerFallbackValue(const GetInvoicesParams());
  });

  InvoiceListBloc buildBloc() =>
      InvoiceListBloc(getInvoicesUseCase: mockGetInvoices);

  // ---------------------------------------------------------------------------
  // FetchInvoicesEvent
  // ---------------------------------------------------------------------------
  group('FetchInvoicesEvent', () {
    blocTest<InvoiceListBloc, InvoiceListState>(
      'emits [loading, success] with invoices on success',
      setUp: () {
        when(() => mockGetInvoices(any()))
            .thenAnswer((_) async => Right([testInvoice]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const InvoiceListEvent.fetchInvoices()),
      expect: () => [
        const InvoiceListState(status: InvoiceListStatus.loading),
        InvoiceListState(
          status: InvoiceListStatus.success,
          invoices: [testInvoice],
        ),
      ],
      verify: (_) {
        verify(() => mockGetInvoices(const GetInvoicesParams())).called(1);
      },
    );

    blocTest<InvoiceListBloc, InvoiceListState>(
      'emits [loading, failure] on error',
      setUp: () {
        when(() => mockGetInvoices(any()))
            .thenAnswer((_) async => const Left(CacheFailure('db error')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const InvoiceListEvent.fetchInvoices()),
      expect: () => [
        const InvoiceListState(status: InvoiceListStatus.loading),
        const InvoiceListState(
          status: InvoiceListStatus.failure,
          error: CacheFailure('db error'),
        ),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // FilterByDateEvent
  // ---------------------------------------------------------------------------
  group('FilterByDateEvent', () {
    final dateRange = DateTimeRange(
      start: DateTime(2024),
      end: DateTime(2024, 1, 31),
    );

    blocTest<InvoiceListBloc, InvoiceListState>(
      'emits [loading, success] and persists the date filter',
      setUp: () {
        when(() => mockGetInvoices(any()))
            .thenAnswer((_) async => Right([testInvoice]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(InvoiceListEvent.filterByDate(dateRange)),
      expect: () => [
        const InvoiceListState(status: InvoiceListStatus.loading),
        InvoiceListState(
          status: InvoiceListStatus.success,
          invoices: [testInvoice],
          dateFilter: dateRange,
        ),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // FilterByStatusEvent
  // ---------------------------------------------------------------------------
  group('FilterByStatusEvent', () {
    blocTest<InvoiceListBloc, InvoiceListState>(
      'emits [loading, success] and persists the status filter',
      setUp: () {
        when(() => mockGetInvoices(any()))
            .thenAnswer((_) async => Right([testInvoice]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(
        const InvoiceListEvent.filterByStatus([InvoiceStatus.paid]),
      ),
      expect: () => [
        const InvoiceListState(status: InvoiceListStatus.loading),
        InvoiceListState(
          status: InvoiceListStatus.success,
          invoices: [testInvoice],
          statusFilter: const [InvoiceStatus.paid],
        ),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // ClearFiltersEvent
  // ---------------------------------------------------------------------------
  group('ClearFiltersEvent', () {
    blocTest<InvoiceListBloc, InvoiceListState>(
      'resets filters and reloads invoices',
      setUp: () {
        when(() => mockGetInvoices(any()))
            .thenAnswer((_) async => Right([testInvoice]));
      },
      build: buildBloc,
      seed: () => InvoiceListState(
        status: InvoiceListStatus.success,
        invoices: [testInvoice],
        statusFilter: const [InvoiceStatus.paid],
        dateFilter: DateTimeRange(
          start: DateTime(2024),
          end: DateTime(2024, 1, 31),
        ),
      ),
      act: (bloc) => bloc.add(const InvoiceListEvent.clearFilters()),
      expect: () => [
        InvoiceListState(
          status: InvoiceListStatus.loading,
          invoices: [testInvoice],
          statusFilter: const [InvoiceStatus.paid],
          dateFilter: DateTimeRange(
            start: DateTime(2024),
            end: DateTime(2024, 1, 31),
          ),
        ),
        InvoiceListState(
          status: InvoiceListStatus.success,
          invoices: [testInvoice],
        ),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // SelectInvoiceEvent
  // ---------------------------------------------------------------------------
  group('SelectInvoiceEvent', () {
    blocTest<InvoiceListBloc, InvoiceListState>(
      'emits state with the selected invoice id',
      build: buildBloc,
      act: (bloc) =>
          bloc.add(const InvoiceListEvent.selectInvoice('inv-1')),
      expect: () => [
        const InvoiceListState(selectedInvoiceId: 'inv-1'),
      ],
    );
  });
}
