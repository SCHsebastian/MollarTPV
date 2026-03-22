import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/issue_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_event.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_state.dart';

/// BLoC that handles the invoice issuance flow.
///
/// Receives [InvoiceEvent]s from the UI, executes the corresponding
/// domain Use Case, and emits new [InvoiceState]s.
///
/// Uses [droppable] transformer to ignore duplicate presses while
/// an invoice is already being processed.
class InvoiceBloc extends Bloc<InvoiceEvent, InvoiceState> {
  InvoiceBloc({
    required IssueInvoiceUseCase issueInvoiceUseCase,
  })  : _issueInvoiceUseCase = issueInvoiceUseCase,
        super(const InvoiceInitial()) {
    on<InvoiceIssuePressed>(
      _onIssueInvoice,
      transformer: droppable(),
    );
  }

  final IssueInvoiceUseCase _issueInvoiceUseCase;

  Future<void> _onIssueInvoice(
    InvoiceIssuePressed event,
    Emitter<InvoiceState> emit,
  ) async {
    emit(const InvoiceLoading());

    final result = await _issueInvoiceUseCase(
      IssueInvoiceParams(
        lineItems: event.lineItems,
      ),
    );

    result.fold(
      (failure) => emit(InvoiceError(message: failure.message)),
      (invoice) => emit(InvoiceSuccess(invoice: invoice)),
    );
  }
}
