import 'package:feature_invoice/src/presentation/bloc/invoice_detail_event.dart';
import 'package:feature_invoice/src/presentation/bloc/invoice_detail_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// BLoC that manages the invoice detail view and lifecycle operations.
class InvoiceDetailBloc extends Bloc<InvoiceDetailEvent, InvoiceDetailState> {
  InvoiceDetailBloc({
    required GetInvoiceUseCase getInvoice,
    required VoidInvoiceUseCase voidInvoice,
    required ExportInvoiceUseCase exportInvoice,
    required BusinessConfigRepository configRepository,
  }) : _getInvoice = getInvoice,
       _voidInvoice = voidInvoice,
       _exportInvoice = exportInvoice,
       _configRepository = configRepository,
       super(const InvoiceDetailState()) {
    on<FetchInvoiceEvent>(_onFetchInvoice);
    on<VoidInvoiceDetailEvent>(_onVoidInvoice);
    on<ExportToPdfEvent>(_onExportToPdf);
    on<ReprintReceiptEvent>(_onReprintReceipt);
  }

  final GetInvoiceUseCase _getInvoice;
  final VoidInvoiceUseCase _voidInvoice;
  final ExportInvoiceUseCase _exportInvoice;
  final BusinessConfigRepository _configRepository;

  Future<void> _onFetchInvoice(
    FetchInvoiceEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        status: InvoiceDetailStatus.loading,
        actionStatus: ActionStatus.idle,
      ),
    );

    final result = await _getInvoice(event.invoiceId);

    await result.fold(
      (failure) async => emit(
        state.copyWith(status: InvoiceDetailStatus.failure, error: failure),
      ),
      (invoice) async {
        final configResult = await _configRepository.getConfig();
        final nif = configResult.fold(
          (_) => '',
          (config) => config?.nif.value ?? '',
        );
        emit(
          state.copyWith(
            status: InvoiceDetailStatus.success,
            invoice: invoice,
            nif: nif,
          ),
        );
      },
    );
  }

  Future<void> _onVoidInvoice(
    VoidInvoiceDetailEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    if (state.status != InvoiceDetailStatus.success || state.invoice == null) {
      return;
    }

    emit(state.copyWith(actionStatus: ActionStatus.inProgress));

    final result = await _voidInvoice(state.invoice!.id);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: InvoiceDetailStatus.failure,
          actionStatus: ActionStatus.idle,
          error: failure,
        ),
      ),
      (_) {
        // Re-fetch to get updated status
        add(FetchInvoiceEvent(state.invoice!.id));
      },
    );
  }

  Future<void> _onExportToPdf(
    ExportToPdfEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    if (state.status != InvoiceDetailStatus.success || state.invoice == null) {
      return;
    }

    emit(state.copyWith(actionStatus: ActionStatus.inProgress));

    final result = await _exportInvoice(state.invoice!.id);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: InvoiceDetailStatus.failure,
          actionStatus: ActionStatus.idle,
          error: failure,
        ),
      ),
      (path) => emit(
        state.copyWith(
          actionStatus: ActionStatus.success,
          actionMessage: 'Invoice exported to $path',
        ),
      ),
    );
  }

  Future<void> _onReprintReceipt(
    ReprintReceiptEvent event,
    Emitter<InvoiceDetailState> emit,
  ) async {
    if (state.status != InvoiceDetailStatus.success || state.invoice == null) {
      return;
    }

    emit(state.copyWith(actionStatus: ActionStatus.inProgress));

    final result = await _exportInvoice(state.invoice!.id);

    result.fold(
      (failure) => emit(
        state.copyWith(
          status: InvoiceDetailStatus.failure,
          actionStatus: ActionStatus.idle,
          error: failure,
        ),
      ),
      (path) => emit(
        state.copyWith(
          actionStatus: ActionStatus.success,
          actionMessage: 'Receipt ready: $path',
        ),
      ),
    );
  }
}
