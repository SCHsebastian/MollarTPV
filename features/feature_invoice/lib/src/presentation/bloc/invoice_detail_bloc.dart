import 'package:feature_invoice/src/presentation/bloc/invoice_detail_event.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// BLoC that manages the invoice detail view and lifecycle operations.
class InvoiceDetailBloc
    extends Bloc<InvoiceDetailEvent, InvoiceDetailState> {
  InvoiceDetailBloc({
    required GetInvoiceUseCase getInvoice,
    required VoidInvoiceUseCase voidInvoice,
    required ExportInvoiceUseCase exportInvoice,
  })  : _getInvoice = getInvoice,
        _voidInvoice = voidInvoice,
        _exportInvoice = exportInvoice,
        super(const InvoiceDetailInitial()) {
    on<FetchInvoiceEvent>(_onFetchInvoice);
    on<VoidInvoiceDetailEvent>(_onVoidInvoice);
    on<ExportToPdfEvent>(_onExportToPdf);
    on<ReprintReceiptEvent>(_onReprintReceipt);
  }

  final GetInvoiceUseCase _getInvoice;
  final VoidInvoiceUseCase _voidInvoice;
  final ExportInvoiceUseCase _exportInvoice;

  Future<void> _onFetchInvoice(
    FetchInvoiceEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    emit(const InvoiceDetailLoading());

    final result = await _getInvoice(event.invoiceId);

    result.fold(
      (failure) => emit(InvoiceDetailError(failure)),
      (invoice) => emit(InvoiceDetailLoaded(invoice)),
    );
  }

  Future<void> _onVoidInvoice(
    VoidInvoiceDetailEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceDetailLoaded) return;

    final invoice = currentState.invoice;
    emit(InvoiceDetailActionInProgress(invoice));

    final result = await _voidInvoice(invoice.id);

    result.fold(
      (failure) => emit(InvoiceDetailError(failure)),
      (_) {
        // Re-fetch to get updated status
        add(FetchInvoiceEvent(invoice.id));
      },
    );
  }

  Future<void> _onExportToPdf(
    ExportToPdfEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceDetailLoaded) return;

    final invoice = currentState.invoice;
    emit(InvoiceDetailActionInProgress(invoice));

    final result = await _exportInvoice(invoice.id);

    result.fold(
      (failure) => emit(InvoiceDetailError(failure)),
      (path) => emit(
        InvoiceDetailActionSuccess(
          invoice: invoice,
          message: 'Invoice exported to $path',
        ),
      ),
    );
  }

  Future<void> _onReprintReceipt(
    ReprintReceiptEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    final currentState = state;
    if (currentState is! InvoiceDetailLoaded) return;

    final invoice = currentState.invoice;
    emit(InvoiceDetailActionInProgress(invoice));

    // TODO(sebastian): Implement print logic.
    emit(
      InvoiceDetailActionSuccess(
        invoice: invoice,
        message: 'Print dialog opened',
      ),
    );
  }
}
