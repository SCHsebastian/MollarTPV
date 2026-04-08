import 'package:equatable/equatable.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

enum PaymentStatus { initial, confirmed }

class PaymentState extends Equatable {
  const PaymentState({
    required this.total,
    this.activeMethod = PaymentMethod.cash,
    this.entries = const [],
    this.currentInput = '',
    this.isSplitMode = false,
    this.status = PaymentStatus.initial,
    this.confirmedEntries,
  });

  final double total;
  final PaymentMethod activeMethod;
  final List<PaymentEntry> entries;
  final String currentInput;
  final bool isSplitMode;
  final PaymentStatus status;
  final List<PaymentEntry>? confirmedEntries;

  /// Parses [currentInput] to a double. Returns 0 if empty or unparseable.
  double get currentAmount {
    if (currentInput.isEmpty) return 0;
    return double.tryParse(currentInput) ?? 0;
  }

  /// Sum of all confirmed [entries].
  double get totalPaid =>
      entries.fold(0.0, (double s, PaymentEntry e) => s + e.amount.value);

  /// How much is still owed (from confirmed entries only).
  double get remaining => total - totalPaid;

  // ── Cash mode (non-split) helpers ──────────────────────────────────────

  /// In cash mode the numpad input is the tendered amount.
  /// Confirm is enabled when tendered >= total.
  bool get canConfirmCash => currentAmount >= total - 0.001;

  /// Change due when paying cash (tendered minus total).
  double get cashChange {
    if (!canConfirmCash) return 0;
    return currentAmount - total;
  }

  // ── Split mode helpers ─────────────────────────────────────────────────

  /// Whether all confirmed split entries fully cover the total.
  bool get canConfirmSplit => remaining <= 0.001;

  /// Change due to the customer in split mode (cash entries only).
  double get splitChange {
    if (!canConfirmSplit) return 0;
    final cashTotal = entries
        .where((PaymentEntry e) => e.method == PaymentMethod.cash)
        .fold(0.0, (double s, PaymentEntry e) => s + e.amount.value);
    if (cashTotal == 0) return 0;
    final nonCashTotal = totalPaid - cashTotal;
    final cashOwed = total - nonCashTotal;
    final changeAmount = cashTotal - cashOwed;
    return changeAmount < 0 ? 0 : changeAmount;
  }

  PaymentState copyWith({
    double? total,
    PaymentMethod? activeMethod,
    List<PaymentEntry>? entries,
    String? currentInput,
    bool? isSplitMode,
    PaymentStatus? status,
    List<PaymentEntry>? Function()? confirmedEntries,
  }) {
    return PaymentState(
      total: total ?? this.total,
      activeMethod: activeMethod ?? this.activeMethod,
      entries: entries ?? this.entries,
      currentInput: currentInput ?? this.currentInput,
      isSplitMode: isSplitMode ?? this.isSplitMode,
      status: status ?? this.status,
      confirmedEntries: confirmedEntries != null
          ? confirmedEntries()
          : this.confirmedEntries,
    );
  }

  @override
  List<Object?> get props => [
        total,
        activeMethod,
        entries,
        currentInput,
        isSplitMode,
        status,
        confirmedEntries,
      ];
}
