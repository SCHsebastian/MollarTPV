import 'package:feature_invoice/src/presentation/bloc/invoice_list_event.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_list_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// BLoC that manages the invoice list and filtering state.
class InvoiceListBloc extends Bloc<InvoiceListEvent, InvoiceListState> {
  InvoiceListBloc({required GetInvoicesUseCase getInvoicesUseCase})
    : _getInvoicesUseCase = getInvoicesUseCase,
      super(const InvoiceListState()) {
    on<FetchInvoicesEvent>(_onFetchInvoices);
    on<FilterByDateEvent>(_onFilterByDate);
    on<FilterByStatusEvent>(_onFilterByStatus);
    on<ClearFiltersEvent>(_onClearFilters);
    on<SelectInvoiceEvent>(_onSelectInvoice);
  }

  final GetInvoicesUseCase _getInvoicesUseCase;

  Future<void> _onFetchInvoices(
    FetchInvoicesEvent event,
    Emitter<InvoiceListState> emit,
  ) async {
    emit(state.copyWith(status: InvoiceListStatus.loading));

    final result = await _getInvoicesUseCase(const GetInvoicesParams());

    result.fold(
      (failure) => emit(
        state.copyWith(status: InvoiceListStatus.failure, error: failure),
      ),
      (invoices) => emit(
        state.copyWith(status: InvoiceListStatus.success, invoices: invoices),
      ),
    );
  }

  Future<void> _onFilterByDate(
    FilterByDateEvent event,
    Emitter<InvoiceListState> emit,
  ) async {
    emit(state.copyWith(status: InvoiceListStatus.loading));

    final result = await _getInvoicesUseCase(
      GetInvoicesParams(
        startDate: event.dateRange.start,
        endDate: event.dateRange.end,
        statuses: state.statusFilter,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(status: InvoiceListStatus.failure, error: failure),
      ),
      (invoices) => emit(
        state.copyWith(
          status: InvoiceListStatus.success,
          invoices: invoices,
          dateFilter: event.dateRange,
        ),
      ),
    );
  }

  Future<void> _onFilterByStatus(
    FilterByStatusEvent event,
    Emitter<InvoiceListState> emit,
  ) async {
    emit(state.copyWith(status: InvoiceListStatus.loading));

    final result = await _getInvoicesUseCase(
      GetInvoicesParams(
        startDate: state.dateFilter?.start,
        endDate: state.dateFilter?.end,
        statuses: event.statuses,
      ),
    );

    result.fold(
      (failure) => emit(
        state.copyWith(status: InvoiceListStatus.failure, error: failure),
      ),
      (invoices) => emit(
        state.copyWith(
          status: InvoiceListStatus.success,
          invoices: invoices,
          statusFilter: event.statuses,
        ),
      ),
    );
  }

  Future<void> _onClearFilters(
    ClearFiltersEvent event,
    Emitter<InvoiceListState> emit,
  ) async {
    emit(state.copyWith(status: InvoiceListStatus.loading));

    final result = await _getInvoicesUseCase(const GetInvoicesParams());

    result.fold(
      (failure) => emit(
        state.copyWith(status: InvoiceListStatus.failure, error: failure),
      ),
      (invoices) => emit(
        InvoiceListState(status: InvoiceListStatus.success, invoices: invoices),
      ),
    );
  }

  void _onSelectInvoice(
    SelectInvoiceEvent event,
    Emitter<InvoiceListState> emit,
  ) {
    emit(state.copyWith(selectedInvoiceId: event.invoiceId));
  }
}
