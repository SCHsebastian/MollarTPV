import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/features/feature_pos/domain/entities/cart_item.dart';

part 'cart_state.freezed.dart';

@freezed
abstract class CartState with _$CartState {
  const factory CartState({
    /// All pending orders keyed by order number.
    @Default({1: []}) Map<int, List<CartItem>> orders,

    /// Currently active order number.
    @Default(1) int activeOrderId,

    /// Next order number to assign.
    @Default(2) int nextOrderId,

    @Default(false) bool isProcessing,
    String? checkoutError,
    String? checkoutInvoiceId,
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

  int get totalItems => items.fold<int>(0, (sum, i) => sum + i.quantity);

  double get subtotal {
    return items.fold<double>(
      0,
      (sum, item) => sum + item.lineTotal - item.taxAmount,
    );
  }

  double get totalTax => items.fold<double>(0, (sum, i) => sum + i.taxAmount);

  double get total => items.fold<double>(0, (sum, i) => sum + i.lineTotal);

  Map<IvaType, double> get taxBreakdown {
    final map = <IvaType, double>{};
    for (final item in items) {
      map.update(
        item.product.ivaType,
        (existing) => existing + item.taxAmount,
        ifAbsent: () => item.taxAmount,
      );
    }
    return map;
  }

  bool get isEmpty => items.isEmpty;
}
