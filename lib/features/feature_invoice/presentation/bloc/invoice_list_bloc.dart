import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoices_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_list_state.dart';

/// BLoC that manages the invoice list and filtering state.
class InvoiceListBloc extends Bloc<InvoiceListEvent, InvoiceListState> {
  InvoiceListBloc({
    required GetInvoicesUseCase getInvoicesUseCase,
  })  : _getInvoicesUseCase = getInvoicesUseCase,
        super(const InvoiceListInitial()) {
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
    emit(const InvoiceListLoading());

    final result = await _getInvoicesUseCase(
      const GetInvoicesParams(),
    );

    result.fold(
      (failure) => emit(InvoiceListError(failure)),
      (invoices) => emit(InvoiceListLoaded(invoices: invoices)),
    );
  }

  Future<void> _onFilterByDate(
    FilterByDateEvent event,
    Emitter<InvoiceListState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceListLoaded) return;

    emit(const InvoiceListLoading());

    final result = await _getInvoicesUseCase(
      GetInvoicesParams(
        startDate: event.dateRange.start,
        endDate: event.dateRange.end,
        statuses: currentState.statusFilter,
      ),
    );

    result.fold(
      (failure) => emit(InvoiceListError(failure)),
      (invoices) => emit(
        InvoiceListLoaded(
          invoices: invoices,
          dateFilter: event.dateRange,
          statusFilter: currentState.statusFilter,
          selectedInvoiceId: currentState.selectedInvoiceId,
        ),
      ),
    );
  }

  Future<void> _onFilterByStatus(
    FilterByStatusEvent event,
    Emitter<InvoiceListState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceListLoaded) return;

    emit(const InvoiceListLoading());

    final result = await _getInvoicesUseCase(
      GetInvoicesParams(
        startDate: currentState.dateFilter?.start,
        endDate: currentState.dateFilter?.end,
        statuses: event.statuses,
      ),
    );

    result.fold(
      (failure) => emit(InvoiceListError(failure)),
      (invoices) => emit(
        InvoiceListLoaded(
          invoices: invoices,
          dateFilter: currentState.dateFilter,
          statusFilter: event.statuses,
          selectedInvoiceId: currentState.selectedInvoiceId,
        ),
      ),
    );
  }

  Future<void> _onClearFilters(
    ClearFiltersEvent event,
    Emitter<InvoiceListState> emit,
  ) async {
    emit(const InvoiceListLoading());

    final result = await _getInvoicesUseCase(
      const GetInvoicesParams(),
    );

    result.fold(
      (failure) => emit(InvoiceListError(failure)),
      (invoices) => emit(InvoiceListLoaded(invoices: invoices)),
    );
  }

  void _onSelectInvoice(
    SelectInvoiceEvent event,
    Emitter<InvoiceListState> emit,
  ) {
    final currentState = state;
    if (currentState is! InvoiceListLoaded) return;

    emit(currentState.copyWith(selectedInvoiceId: event.invoiceId));
  }
}
