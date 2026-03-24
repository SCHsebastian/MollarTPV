import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

part 'payment_state.freezed.dart';

@freezed
abstract class PaymentState with _$PaymentState {
  const factory PaymentState({
    required double total,
    @Default(PaymentMethod.cash) PaymentMethod activeMethod,
    @Default([]) List<PaymentEntry> entries,
    @Default('') String currentInput,
    @Default(false) bool isSplitMode,
  }) = _PaymentState;

  const PaymentState._();

  /// Parses [currentInput] to a double. Returns 0 if empty or unparseable.
  double get currentAmount {
    if (currentInput.isEmpty) return 0;
    return double.tryParse(currentInput) ?? 0;
  }

  /// Sum of all confirmed [entries].
  double get totalPaid =>
      entries.fold(0.0, (double s, PaymentEntry e) => s + e.amount);

  /// How much is still owed.
  double get remaining => total - totalPaid;

  /// Change due to the customer (cash only; card never gives change).
  ///
  /// Only meaningful when [canConfirm] is true. Calculates cash tendered
  /// minus the portion of the total that cash must cover (total minus
  /// non-cash).
  double get change {
    if (!canConfirm) return 0;
    final cashTotal = entries
        .where((PaymentEntry e) => e.method == PaymentMethod.cash)
        .fold(0.0, (double s, PaymentEntry e) => s + e.amount);
    // No cash tendered means no cash change possible.
    if (cashTotal == 0) return 0;
    final nonCashTotal = totalPaid - cashTotal;
    // The portion of the bill that cash must cover.
    final cashOwed = total - nonCashTotal;
    final changeAmount = cashTotal - cashOwed;
    return changeAmount < 0 ? 0 : changeAmount;
  }

  /// Whether the total has been fully covered (within floating-point
  /// tolerance.
  bool get canConfirm => remaining <= 0.001;
}
