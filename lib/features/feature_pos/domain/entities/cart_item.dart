import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';

part 'cart_item.freezed.dart';

@freezed
abstract class CartItem with _$CartItem {
  const factory CartItem({
    required Product product,
    required int quantity,
  }) = _CartItem;

  const CartItem._();

  /// Line total (tax-inclusive).
  double get lineTotal => product.pvp * quantity;

  /// Tax amount for this line.
  double get taxAmount =>
      lineTotal - (lineTotal / (1 + product.ivaType.rate / 100));
}
