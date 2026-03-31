import 'package:feature_invoice/src/presentation/bloc/rectificativa_event.dart';
import 'package:feature_invoice/src/presentation/bloc/rectificativa_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class RectificativaBloc extends Bloc<RectificativaEvent, RectificativaState> {
  RectificativaBloc({
    required GetInvoiceUseCase getInvoice,
    required IssueRectificativaUseCase issueRectificativa,
  })  : _getInvoice = getInvoice,
        _issueRectificativa = issueRectificativa,
        super(const RectificativaState.loading()) {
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

  // Intermediate state for back navigation
  CorrectionMethod? _selectedMethod;
  List<InvoiceLineItem>? _lineItems;
  Invoice? _original;

  Future<void> _onLoadOriginal(
    RectificativaLoadOriginal event,
    Emitter<RectificativaState> emit,
  ) async {
    emit(const RectificativaState.loading());
    final result = await _getInvoice(event.invoiceId);
    result.fold(
      (f) => emit(RectificativaState.error(f.message)),
      (invoice) {
        _original = invoice;
        emit(RectificativaState.chooseMethod(original: invoice));
      },
    );
  }

  void _onMethodChosen(
    RectificativaMethodChosen event,
    Emitter<RectificativaState> emit,
  ) {
    final original = _original;
    if (original == null) return;
    _selectedMethod = event.method;

    if (event.method == CorrectionMethod.sustitution) {
      _lineItems = List.of(original.lineItems);
      emit(RectificativaState.editItems(
        original: original,
        method: event.method,
        lineItems: _lineItems!,
      ));
    } else {
      emit(RectificativaState.enterAdjustment(
        original: original,
        method: event.method,
      ));
    }
  }

  void _onLineItemsUpdated(
    RectificativaLineItemsUpdated event,
    Emitter<RectificativaState> emit,
  ) {
    _lineItems = event.items;
    final original = _original;
    final method = _selectedMethod;
    if (original == null || method == null) return;
    emit(RectificativaState.editItems(
      original: original,
      method: method,
      lineItems: event.items,
    ));
  }

  void _onAdjustmentUpdated(
    RectificativaAdjustmentUpdated event,
    Emitter<RectificativaState> emit,
  ) {
    final original = _original;
    final method = _selectedMethod;
    if (original == null || method == null) return;

    // Build a single adjustment line item; quantity sign encodes refund/surcharge.
    _lineItems = [
      InvoiceLineItem(
        description: event.description.isEmpty
            ? 'Price correction'
            : event.description,
        quantity: event.amount < 0 ? -1 : 1,
        unitPrice: Money.fromTrusted(event.amount.abs()),
        ivaType: event.ivaType,
      ),
    ];

    emit(RectificativaState.enterAdjustment(
      original: original,
      method: method,
      description: event.description,
      amount: event.amount,
      ivaType: event.ivaType,
    ));
  }

  void _onProceedToConfirm(
    RectificativaProceedToConfirm event,
    Emitter<RectificativaState> emit,
  ) {
    final original = _original;
    final method = _selectedMethod;
    final lineItems = _lineItems;
    if (original == null ||
        method == null ||
        lineItems == null ||
        lineItems.isEmpty) {
      return;
    }

    // F2/R5 (simplified) → R5; F1/R1 (full) → R1
    final isSimplified =
        original.invoiceType == InvoiceType.f2 ||
        original.invoiceType == InvoiceType.r5;
    final rectType = isSimplified
        ? InvoiceType.r5
        : InvoiceType.r1;
    final seriesPrefix = 'R${original.seriesPrefix.value}';

    const calculator = TaxBreakdownCalculator();
    final taxResult = calculator.calculate(lineItems);

    emit(RectificativaState.confirm(
      original: original,
      method: method,
      lineItems: lineItems,
      rectificativaType: rectType,
      seriesPrefix: seriesPrefix,
      totalAmount: taxResult.totalAmount,
    ));
  }

  Future<void> _onConfirmed(
    RectificativaConfirmed event,
    Emitter<RectificativaState> emit,
  ) async {
    final original = _original;
    final method = _selectedMethod;
    final lineItems = _lineItems;
    if (original == null || method == null || lineItems == null) return;

    emit(const RectificativaState.processing());

    final result = await _issueRectificativa(IssueRectificativaParams(
      originalInvoiceId: original.id,
      correctionMethod: method,
      lineItems: lineItems,
      payments: event.payments,
      clientId: original.clientId,
    ));

    result.fold(
      (f) => emit(RectificativaState.error(f.message)),
      (r) => emit(RectificativaState.success(rectificativa: r.rectificativa)),
    );
  }

  void _onBackPressed(
    RectificativaBackPressed event,
    Emitter<RectificativaState> emit,
  ) {
    final original = _original;
    if (original == null) return;

    final current = state;
    if (current is RectificativaConfirm) {
      if (_selectedMethod == CorrectionMethod.sustitution) {
        emit(RectificativaState.editItems(
          original: original,
          method: _selectedMethod!,
          lineItems: _lineItems ?? original.lineItems,
        ));
      } else {
        emit(RectificativaState.enterAdjustment(
          original: original,
          method: _selectedMethod!,
        ));
      }
    } else if (current is RectificativaEditItems ||
        current is RectificativaEnterAdjustment) {
      emit(RectificativaState.chooseMethod(original: original));
    }
  }
}
