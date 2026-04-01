import 'package:feature_pos/src/domain/entities/cart_item.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'cart_state.freezed.dart';

@freezed
abstract class CartState with _$CartState {
  const factory CartState({
    /// All pending orders keyed by order number.
    @Default({1: <CartItem>[]}) Map<int, List<CartItem>> orders,

    /// Currently active order number.
    @Default(1) int activeOrderId,

    /// Next order number to assign.
    @Default(2) int nextOrderId,

    @Default(false) bool isProcessing,
    String? checkoutError,
    String? checkoutInvoiceId,

    /// When true, the UI should navigate to the client picker.
    @Default(false) bool navigateToClientPicker,

    /// When true, checkout was blocked because F1 is required (> 3,000€).
    @Default(false) bool f1Required,

    /// When true, the UI should show the payment bottom sheet.
    @Default(false) bool showPaymentSheet,

    /// Change amount from the last successful checkout.
    @Default(0.0) double checkoutChange,

    /// Client ID stored while waiting for payment confirmation (F1 flow).
    String? pendingClientId,
  }) = _CartState;

  const CartState._();

  /// Items of the currently active order.
  List<CartItem> get items => orders[activeOrderId] ?? const [];

  /// All order IDs that have items (non-empty orders).
  List<int> get pendingOrderIds =>
      orders.entries
          .where((e) => e.value.isNotEmpty)
          .map((e) => e.key)
          .toList()
        ..sort();

  int get totalItems =>
      items.fold<int>(0, (sum, i) => sum + i.quantity);

  Money get subtotal {
    return items.fold<Money>(
      Money.zero,
      (sum, item) => sum + (item.lineTotal - item.taxAmount),
    );
  }

  Money get totalTax =>
      items.fold<Money>(Money.zero, (sum, i) => sum + i.taxAmount);

  Money get total =>
      items.fold<Money>(Money.zero, (sum, i) => sum + i.lineTotal);

  Map<IvaType, Money> get taxBreakdown {
    final map = <IvaType, Money>{};
    for (final item in items) {
      map.update(
        item.ivaType,
        (existing) => existing + item.taxAmount,
        ifAbsent: () => item.taxAmount,
      );
    }
    return map;
  }

  bool get isEmpty => items.isEmpty;
}
