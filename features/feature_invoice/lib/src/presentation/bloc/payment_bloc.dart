import 'package:feature_invoice/src/presentation/bloc/payment_event.dart';
import 'package:feature_invoice/src/presentation/bloc/payment_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

/// BLoC that manages payment method selection, amount entry, split payments,
/// and change calculation for the POS checkout bottom sheet.
///
/// All business logic (entry creation, confirmation) lives here.
/// The UI only dispatches events and reads state.
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc({required double total}) : super(PaymentState(total: total)) {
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
    on<PaymentSplitModeToggled>(_onSplitModeToggled);
    on<PaymentConfirmPressed>(_onConfirmPressed);
  }

  void _onMethodSelected(
    PaymentMethodSelected event,
    Emitter<PaymentState> emit,
  ) {
    emit(state.copyWith(activeMethod: event.method, currentInput: ''));
  }

  void _onAmountUpdated(
    PaymentAmountUpdated event,
    Emitter<PaymentState> emit,
  ) {
    emit(state.copyWith(currentInput: event.amount.toStringAsFixed(2)));
  }

  void _onQuickAmount(
    PaymentQuickAmountPressed event,
    Emitter<PaymentState> emit,
  ) {
    // Populate current input so the user can review before confirming.
    emit(state.copyWith(currentInput: event.amount.toStringAsFixed(2)));
  }

  void _onExactAmount(
    PaymentExactAmountPressed event,
    Emitter<PaymentState> emit,
  ) {
    final remaining = state.isSplitMode ? state.remaining : state.total;
    if (remaining <= 0) return;

    emit(state.copyWith(currentInput: remaining.toStringAsFixed(2)));
  }

  void _onRestAmount(
    PaymentRestAmountPressed event,
    Emitter<PaymentState> emit,
  ) {
    final remaining = state.remaining;
    if (remaining <= 0) return;
    emit(state.copyWith(currentInput: remaining.toStringAsFixed(2)));
  }

  void _onSplitEntryConfirmed(
    PaymentSplitEntryConfirmed event,
    Emitter<PaymentState> emit,
  ) {
    final amount = state.currentAmount;
    if (amount <= 0) return;

    final entry = PaymentEntry(
      method: state.activeMethod,
      amount: Money.fromTrusted(amount),
    );
    emit(state.copyWith(entries: [...state.entries, entry], currentInput: ''));
  }

  void _onSplitEntryRemoved(
    PaymentSplitEntryRemoved event,
    Emitter<PaymentState> emit,
  ) {
    if (event.index < 0 || event.index >= state.entries.length) return;
    final entries = List<PaymentEntry>.of(state.entries)..removeAt(event.index);
    emit(state.copyWith(entries: entries));
  }

  void _onSplitModeToggled(
    PaymentSplitModeToggled event,
    Emitter<PaymentState> emit,
  ) {
    emit(state.copyWith(
      isSplitMode: event.enabled,
      currentInput: '',
    ));
  }

  /// Creates the final payment entries and signals the UI to pop.
  ///
  /// - **Cash mode**: creates a single cash entry from [currentInput].
  /// - **Card mode**: creates a single card entry for the full total.
  /// - **Split mode**: uses the already-confirmed [entries].
  void _onConfirmPressed(
    PaymentConfirmPressed event,
    Emitter<PaymentState> emit,
  ) {
    if (state.isSplitMode) {
      if (!state.canConfirmSplit) return;
      emit(state.copyWith(
        status: PaymentStatus.confirmed,
        confirmedEntries: () => state.entries,
      ));
      return;
    }

    // Non-split: create a single entry for the active method.
    final amount = state.activeMethod == PaymentMethod.card
        ? state.total
        : state.currentAmount;
    if (amount <= 0) return;

    final entry = PaymentEntry(
      method: state.activeMethod,
      amount: Money.fromTrusted(amount),
    );
    emit(state.copyWith(
      status: PaymentStatus.confirmed,
      confirmedEntries: () => [entry],
    ));
  }

  void _onDigitPressed(PaymentDigitPressed event, Emitter<PaymentState> emit) {
    var input = state.currentInput;

    if (event.digit == '.') {
      if (input.contains('.')) return;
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

  void _onBackspace(PaymentBackspacePressed event, Emitter<PaymentState> emit) {
    if (state.currentInput.isEmpty) return;
    emit(
      state.copyWith(
        currentInput: state.currentInput.substring(
          0,
          state.currentInput.length - 1,
        ),
      ),
    );
  }

  void _onClear(PaymentClearPressed event, Emitter<PaymentState> emit) {
    emit(state.copyWith(currentInput: ''));
  }
}
