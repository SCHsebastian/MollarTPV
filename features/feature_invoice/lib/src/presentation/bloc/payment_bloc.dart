import 'package:feature_invoice/src/presentation/bloc/payment_event.dart';
import 'package:feature_invoice/src/presentation/bloc/payment_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// BLoC that manages payment method selection, amount entry, split payments,
/// and change calculation for the POS checkout bottom sheet.
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc({required double total})
      : super(PaymentState(total: total)) {
    on<PaymentMethodSelected>(_onMethodSelected);
    on<PaymentAmountUpdated>(_onAmountUpdated);
    on<PaymentQuickAmountPressed>(_onQuickAmount);
    on<PaymentExactAmountPressed>(_onExactAmount);
    on<PaymentSplitEntryConfirmed>(_onSplitEntryConfirmed);
    on<PaymentSplitEntryRemoved>(_onSplitEntryRemoved);
    on<PaymentRestAmountPressed>(_onRestAmount);
    on<PaymentDigitPressed>(_onDigitPressed);
    on<PaymentBackspacePressed>(_onBackspace);
    on<PaymentClearPressed>(_onClear);
  }

  void _onMethodSelected(
    PaymentMethodSelected event,
    Emitter<PaymentState> emit,
  ) {
    emit(state.copyWith(
      activeMethod: event.method,
      currentInput: '',
    ));
  }

  void _onAmountUpdated(
    PaymentAmountUpdated event,
    Emitter<PaymentState> emit,
  ) {
    emit(state.copyWith(
      currentInput: event.amount.toStringAsFixed(2),
    ));
  }

  void _onQuickAmount(
    PaymentQuickAmountPressed event,
    Emitter<PaymentState> emit,
  ) {
    if (state.isSplitMode) {
      // In split mode, populate current input so the user can review/confirm.
      emit(state.copyWith(
        currentInput: event.amount.toStringAsFixed(2),
      ));
    } else {
      // In single-method mode, create the entry directly.
      final entry = PaymentEntry(
        method: state.activeMethod,
        amount: event.amount,
      );
      emit(state.copyWith(
        entries: [...state.entries, entry],
        currentInput: '',
      ));
    }
  }

  void _onExactAmount(
    PaymentExactAmountPressed event,
    Emitter<PaymentState> emit,
  ) {
    final remaining = state.remaining;
    if (remaining <= 0) return;

    if (state.isSplitMode) {
      emit(state.copyWith(
        currentInput: remaining.toStringAsFixed(2),
      ));
    } else {
      final entry = PaymentEntry(
        method: state.activeMethod,
        amount: remaining,
      );
      emit(state.copyWith(
        entries: [...state.entries, entry],
        currentInput: '',
      ));
    }
  }

  void _onRestAmount(
    PaymentRestAmountPressed event,
    Emitter<PaymentState> emit,
  ) {
    final remaining = state.remaining;
    if (remaining <= 0) return;
    emit(state.copyWith(
      currentInput: remaining.toStringAsFixed(2),
    ));
  }

  void _onSplitEntryConfirmed(
    PaymentSplitEntryConfirmed event,
    Emitter<PaymentState> emit,
  ) {
    final amount = state.currentAmount;
    if (amount <= 0) return;

    final entry = PaymentEntry(method: state.activeMethod, amount: amount);
    emit(state.copyWith(
      entries: [...state.entries, entry],
      currentInput: '',
    ));
  }

  void _onSplitEntryRemoved(
    PaymentSplitEntryRemoved event,
    Emitter<PaymentState> emit,
  ) {
    if (event.index < 0 || event.index >= state.entries.length) return;
    final entries = List<PaymentEntry>.of(state.entries)
      ..removeAt(event.index);
    emit(state.copyWith(entries: entries));
  }

  void _onDigitPressed(
    PaymentDigitPressed event,
    Emitter<PaymentState> emit,
  ) {
    var input = state.currentInput;

    if (event.digit == '.') {
      if (input.contains('.')) return; // already has a decimal point
      if (input.isEmpty) input = '0';
      emit(state.copyWith(currentInput: '$input.'));
      return;
    }

    // Limit to 2 decimal places.
    if (input.contains('.')) {
      final decimalPart = input.split('.').last;
      if (decimalPart.length >= 2) return;
    }

    emit(state.copyWith(currentInput: '$input${event.digit}'));
  }

  void _onBackspace(
    PaymentBackspacePressed event,
    Emitter<PaymentState> emit,
  ) {
    if (state.currentInput.isEmpty) return;
    emit(state.copyWith(
      currentInput:
          state.currentInput.substring(0, state.currentInput.length - 1),
    ));
  }

  void _onClear(
    PaymentClearPressed event,
    Emitter<PaymentState> emit,
  ) {
    emit(state.copyWith(currentInput: ''));
  }
}
