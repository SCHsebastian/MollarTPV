import 'package:feature_invoice/src/presentation/bloc/rectificativa_event.dart';
import 'package:feature_invoice/src/presentation/bloc/rectificativa_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class RectificativaBloc extends Bloc<RectificativaEvent, RectificativaState> {
  RectificativaBloc({
    required GetInvoiceUseCase getInvoice,
    required IssueRectificativaUseCase issueRectificativa,
  }) : _getInvoice = getInvoice,
       _issueRectificativa = issueRectificativa,
       super(const RectificativaState()) {
    on<RectificativaLoadOriginal>(_onLoadOriginal);
    on<RectificativaMethodChosen>(_onMethodChosen);
    on<RectificativaLineItemsUpdated>(_onLineItemsUpdated);
    on<RectificativaAdjustmentUpdated>(_onAdjustmentUpdated);
    on<RectificativaProceedToConfirm>(_onProceedToConfirm);
    on<RectificativaConfirmed>(_onConfirmed);
    on<RectificativaBackPressed>(_onBackPressed);
  }

  final GetInvoiceUseCase _getInvoice;
  final IssueRectificativaUseCase _issueRectificativa;

  Future<void> _onLoadOriginal(
    RectificativaLoadOriginal event,
    Emitter<RectificativaState> emit,
  ) async {
    emit(state.copyWith(step: RectificativaStep.loading));
    final result = await _getInvoice(event.invoiceId);
    result.fold(
      (f) => emit(state.copyWith(step: RectificativaStep.failure, error: f)),
      (invoice) => emit(
        state.copyWith(step: RectificativaStep.chooseMethod, original: invoice),
      ),
    );
  }

  void _onMethodChosen(
    RectificativaMethodChosen event,
    Emitter<RectificativaState> emit,
  ) {
    final original = state.original;
    if (original == null) return;

    if (event.method == CorrectionMethod.sustitution) {
      emit(
        state.copyWith(
          step: RectificativaStep.editItems,
          method: event.method,
          lineItems: List.of(original.lineItems),
        ),
      );
    } else {
      emit(
        state.copyWith(
          step: RectificativaStep.enterAdjustment,
          method: event.method,
        ),
      );
    }
  }

  void _onLineItemsUpdated(
    RectificativaLineItemsUpdated event,
    Emitter<RectificativaState> emit,
  ) {
    final original = state.original;
    final method = state.method;
    if (original == null || method == null) return;
    emit(
      state.copyWith(step: RectificativaStep.editItems, lineItems: event.items),
    );
  }

  void _onAdjustmentUpdated(
    RectificativaAdjustmentUpdated event,
    Emitter<RectificativaState> emit,
  ) {
    final original = state.original;
    final method = state.method;
    if (original == null || method == null) return;

    // Build a single adjustment line item; quantity sign encodes refund/surcharge.
    final lineItems = [
      InvoiceLineItem(
        description: event.description.isEmpty
            ? 'Price correction'
            : event.description,
        quantity: event.amount < 0 ? -1 : 1,
        unitPrice: Money.fromTrusted(event.amount.abs()),
        ivaType: event.ivaType,
      ),
    ];

    emit(
      state.copyWith(
        step: RectificativaStep.enterAdjustment,
        lineItems: lineItems,
        description: event.description,
        adjustmentAmount: event.amount,
        adjustmentIvaType: event.ivaType,
      ),
    );
  }

  void _onProceedToConfirm(
    RectificativaProceedToConfirm event,
    Emitter<RectificativaState> emit,
  ) {
    final original = state.original;
    final method = state.method;
    final lineItems = state.lineItems;
    if (original == null || method == null || lineItems.isEmpty) {
      return;
    }

    final rectType = original.rectificativaType;
    final seriesPrefix = 'R${original.seriesPrefix.value}';

    const calculator = TaxBreakdownCalculator();
    final taxResult = calculator.calculate(lineItems);

    emit(
      state.copyWith(
        step: RectificativaStep.confirm,
        rectificativaType: rectType,
        seriesPrefix: seriesPrefix,
        totalAmount: taxResult.totalAmount,
      ),
    );
  }

  Future<void> _onConfirmed(
    RectificativaConfirmed event,
    Emitter<RectificativaState> emit,
  ) async {
    final original = state.original;
    final method = state.method;
    final lineItems = state.lineItems;
    if (original == null || method == null || lineItems.isEmpty) return;

    emit(state.copyWith(step: RectificativaStep.processing));

    final result = await _issueRectificativa(
      IssueRectificativaParams(
        originalInvoiceId: original.id,
        correctionMethod: method,
        lineItems: lineItems,
        payments: event.payments,
        clientId: original.clientId,
      ),
    );

    result.fold(
      (f) => emit(state.copyWith(step: RectificativaStep.failure, error: f)),
      (r) => emit(
        state.copyWith(
          step: RectificativaStep.success,
          rectificativa: r.rectificativa,
        ),
      ),
    );
  }

  void _onBackPressed(
    RectificativaBackPressed event,
    Emitter<RectificativaState> emit,
  ) {
    final original = state.original;
    if (original == null) return;

    final currentStep = state.step;
    if (currentStep == RectificativaStep.confirm) {
      if (state.method == CorrectionMethod.sustitution) {
        emit(state.copyWith(step: RectificativaStep.editItems));
      } else {
        emit(state.copyWith(step: RectificativaStep.enterAdjustment));
      }
    } else if (currentStep == RectificativaStep.editItems ||
        currentStep == RectificativaStep.enterAdjustment) {
      emit(state.copyWith(step: RectificativaStep.chooseMethod));
    }
  }
}
