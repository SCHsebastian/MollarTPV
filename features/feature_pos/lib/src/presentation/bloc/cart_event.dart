import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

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

  /// Create a new empty order and switch to it.
  const factory CartEvent.newOrder() = CartNewOrder;

  /// Switch to an existing order by its number.
  const factory CartEvent.switchOrder({
    required int orderId,
  }) = CartOrderSwitched;

  /// Delete a pending order (cannot delete the active one if it's
  /// the only one).
  const factory CartEvent.deleteOrder({
    required int orderId,
  }) = CartOrderDeleted;

  /// User requests F1 (factura completa) — triggers client
  /// picker navigation.
  const factory CartEvent.facturaCompletaPressed() =
      CartFacturaCompletaPressed;

  /// Client selected from picker — proceed with F1 checkout.
  const factory CartEvent.clientSelected({
    required String clientId,
  }) = CartClientSelected;

  /// User cancelled client picker — return to cart.
  const factory CartEvent.clientSelectionCancelled() =
      CartClientSelectionCancelled;

  /// Payment confirmed with entries from the payment bottom sheet.
  const factory CartEvent.paymentConfirmed({
    required List<PaymentEntry> payments,
  }) = CartPaymentConfirmed;

  /// User dismissed the payment sheet without paying.
  const factory CartEvent.paymentDismissed() = CartPaymentDismissed;

  /// Add a product with selected complements (always creates a new group).
  const factory CartEvent.addProductWithComplements({
    required Product product,
    required List<Complement> complements,
  }) = CartProductWithComplementsAdded;

  /// Add an ad-hoc (free-form) item to the cart.
  const factory CartEvent.addAdHocItem({
    required String name,
    required double price,
    required IvaType ivaType,
  }) = CartAdHocItemAdded;

  /// Remove a specific complement from a cart item by cart index.
  const factory CartEvent.removeComplement({
    required int cartIndex,
    required String complementId,
  }) = CartComplementRemoved;

  /// Override the price of a cart item at a specific index.
  const factory CartEvent.overridePrice({
    required int cartIndex,
    required double newPrice,
  }) = CartPriceOverridden;

  /// Remove a cart item by its index in the active order.
  const factory CartEvent.removeItemAtIndex({
    required int cartIndex,
  }) = CartItemAtIndexRemoved;

  /// Increment quantity of a cart item by index.
  const factory CartEvent.incrementItemAtIndex({
    required int cartIndex,
    required int step,
  }) = CartItemAtIndexIncremented;

  /// Decrement quantity of a cart item by index.
  const factory CartEvent.decrementItemAtIndex({
    required int cartIndex,
    required int step,
  }) = CartItemAtIndexDecremented;
}
