import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';

part 'cart_event.freezed.dart';

@freezed
sealed class CartEvent with _$CartEvent {
  const factory CartEvent.addProduct({
    required Product product,
  }) = CartProductAdded;

  const factory CartEvent.decrementProduct({
    required String productId,
  }) = CartProductDecremented;

  const factory CartEvent.setQuantity({
    required String productId,
    required int quantity,
  }) = CartQuantitySet;

  const factory CartEvent.removeProduct({
    required String productId,
  }) = CartProductRemoved;

  const factory CartEvent.cleared() = CartCleared;

  const factory CartEvent.checkoutPressed() = CartCheckoutPressed;
}
