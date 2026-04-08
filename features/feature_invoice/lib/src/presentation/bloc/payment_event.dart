import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'payment_event.freezed.dart';

@freezed
sealed class PaymentEvent with _$PaymentEvent {
  /// User selected a payment method tab (cash, card).
  const factory PaymentEvent.methodSelected(PaymentMethod method) =
      PaymentMethodSelected;

  /// User entered/updated the tender amount via numpad.
  const factory PaymentEvent.amountUpdated(double amount) =
      PaymentAmountUpdated;

  /// User pressed a quick amount button (50€, 100€, etc.).
  const factory PaymentEvent.quickAmountPressed(double amount) =
      PaymentQuickAmountPressed;

  /// User pressed "Exact" button — sets amount to remaining.
  const factory PaymentEvent.exactAmountPressed() = PaymentExactAmountPressed;

  /// In split mode: confirms current entry and adds it to the list.
  const factory PaymentEvent.splitEntryConfirmed() = PaymentSplitEntryConfirmed;

  /// In split mode: removes an entry by index.
  const factory PaymentEvent.splitEntryRemoved(int index) =
      PaymentSplitEntryRemoved;

  /// User pressed the "Rest" button — auto-fills remaining amount.
  const factory PaymentEvent.restAmountPressed() = PaymentRestAmountPressed;

  /// Numpad digit pressed (appends to current input).
  const factory PaymentEvent.digitPressed(String digit) = PaymentDigitPressed;

  /// Numpad backspace.
  const factory PaymentEvent.backspacePressed() = PaymentBackspacePressed;

  /// Numpad clear.
  const factory PaymentEvent.clearPressed() = PaymentClearPressed;

  /// User toggled split payment mode on or off.
  const factory PaymentEvent.splitModeToggled({required bool enabled}) =
      PaymentSplitModeToggled;

  /// User pressed the confirm button. The Bloc creates the final
  /// entries and emits [PaymentState.confirmedEntries].
  const factory PaymentEvent.confirmPressed() = PaymentConfirmPressed;
}
