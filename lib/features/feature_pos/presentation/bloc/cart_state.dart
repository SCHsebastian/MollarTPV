import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/features/feature_pos/domain/entities/cart_item.dart';

part 'cart_state.freezed.dart';

@freezed
abstract class CartState with _$CartState {
  const factory CartState({
    @Default([]) List<CartItem> items,
    @Default(false) bool isProcessing,
    String? checkoutError,
    String? checkoutInvoiceId,
  }) = _CartState;

  const CartState._();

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
