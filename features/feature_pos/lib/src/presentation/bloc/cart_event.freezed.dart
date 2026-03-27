// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CartEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CartEvent()';
}


}

/// @nodoc
class $CartEventCopyWith<$Res>  {
$CartEventCopyWith(CartEvent _, $Res Function(CartEvent) __);
}


/// Adds pattern-matching-related methods to [CartEvent].
extension CartEventPatterns on CartEvent {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CartProductAdded value)?  addProduct,TResult Function( CartProductDecremented value)?  decrementProduct,TResult Function( CartQuantitySet value)?  setQuantity,TResult Function( CartProductRemoved value)?  removeProduct,TResult Function( CartCleared value)?  cleared,TResult Function( CartCheckoutPressed value)?  checkoutPressed,TResult Function( CartNewOrder value)?  newOrder,TResult Function( CartOrderSwitched value)?  switchOrder,TResult Function( CartOrderDeleted value)?  deleteOrder,TResult Function( CartFacturaCompletaPressed value)?  facturaCompletaPressed,TResult Function( CartClientSelected value)?  clientSelected,TResult Function( CartClientSelectionCancelled value)?  clientSelectionCancelled,TResult Function( CartPaymentConfirmed value)?  paymentConfirmed,TResult Function( CartPaymentDismissed value)?  paymentDismissed,TResult Function( CartProductWithComplementsAdded value)?  addProductWithComplements,TResult Function( CartAdHocItemAdded value)?  addAdHocItem,TResult Function( CartComplementRemoved value)?  removeComplement,TResult Function( CartPriceOverridden value)?  overridePrice,TResult Function( CartItemAtIndexRemoved value)?  removeItemAtIndex,TResult Function( CartItemAtIndexIncremented value)?  incrementItemAtIndex,TResult Function( CartItemAtIndexDecremented value)?  decrementItemAtIndex,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CartProductAdded() when addProduct != null:
return addProduct(_that);case CartProductDecremented() when decrementProduct != null:
return decrementProduct(_that);case CartQuantitySet() when setQuantity != null:
return setQuantity(_that);case CartProductRemoved() when removeProduct != null:
return removeProduct(_that);case CartCleared() when cleared != null:
return cleared(_that);case CartCheckoutPressed() when checkoutPressed != null:
return checkoutPressed(_that);case CartNewOrder() when newOrder != null:
return newOrder(_that);case CartOrderSwitched() when switchOrder != null:
return switchOrder(_that);case CartOrderDeleted() when deleteOrder != null:
return deleteOrder(_that);case CartFacturaCompletaPressed() when facturaCompletaPressed != null:
return facturaCompletaPressed(_that);case CartClientSelected() when clientSelected != null:
return clientSelected(_that);case CartClientSelectionCancelled() when clientSelectionCancelled != null:
return clientSelectionCancelled(_that);case CartPaymentConfirmed() when paymentConfirmed != null:
return paymentConfirmed(_that);case CartPaymentDismissed() when paymentDismissed != null:
return paymentDismissed(_that);case CartProductWithComplementsAdded() when addProductWithComplements != null:
return addProductWithComplements(_that);case CartAdHocItemAdded() when addAdHocItem != null:
return addAdHocItem(_that);case CartComplementRemoved() when removeComplement != null:
return removeComplement(_that);case CartPriceOverridden() when overridePrice != null:
return overridePrice(_that);case CartItemAtIndexRemoved() when removeItemAtIndex != null:
return removeItemAtIndex(_that);case CartItemAtIndexIncremented() when incrementItemAtIndex != null:
return incrementItemAtIndex(_that);case CartItemAtIndexDecremented() when decrementItemAtIndex != null:
return decrementItemAtIndex(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CartProductAdded value)  addProduct,required TResult Function( CartProductDecremented value)  decrementProduct,required TResult Function( CartQuantitySet value)  setQuantity,required TResult Function( CartProductRemoved value)  removeProduct,required TResult Function( CartCleared value)  cleared,required TResult Function( CartCheckoutPressed value)  checkoutPressed,required TResult Function( CartNewOrder value)  newOrder,required TResult Function( CartOrderSwitched value)  switchOrder,required TResult Function( CartOrderDeleted value)  deleteOrder,required TResult Function( CartFacturaCompletaPressed value)  facturaCompletaPressed,required TResult Function( CartClientSelected value)  clientSelected,required TResult Function( CartClientSelectionCancelled value)  clientSelectionCancelled,required TResult Function( CartPaymentConfirmed value)  paymentConfirmed,required TResult Function( CartPaymentDismissed value)  paymentDismissed,required TResult Function( CartProductWithComplementsAdded value)  addProductWithComplements,required TResult Function( CartAdHocItemAdded value)  addAdHocItem,required TResult Function( CartComplementRemoved value)  removeComplement,required TResult Function( CartPriceOverridden value)  overridePrice,required TResult Function( CartItemAtIndexRemoved value)  removeItemAtIndex,required TResult Function( CartItemAtIndexIncremented value)  incrementItemAtIndex,required TResult Function( CartItemAtIndexDecremented value)  decrementItemAtIndex,}){
final _that = this;
switch (_that) {
case CartProductAdded():
return addProduct(_that);case CartProductDecremented():
return decrementProduct(_that);case CartQuantitySet():
return setQuantity(_that);case CartProductRemoved():
return removeProduct(_that);case CartCleared():
return cleared(_that);case CartCheckoutPressed():
return checkoutPressed(_that);case CartNewOrder():
return newOrder(_that);case CartOrderSwitched():
return switchOrder(_that);case CartOrderDeleted():
return deleteOrder(_that);case CartFacturaCompletaPressed():
return facturaCompletaPressed(_that);case CartClientSelected():
return clientSelected(_that);case CartClientSelectionCancelled():
return clientSelectionCancelled(_that);case CartPaymentConfirmed():
return paymentConfirmed(_that);case CartPaymentDismissed():
return paymentDismissed(_that);case CartProductWithComplementsAdded():
return addProductWithComplements(_that);case CartAdHocItemAdded():
return addAdHocItem(_that);case CartComplementRemoved():
return removeComplement(_that);case CartPriceOverridden():
return overridePrice(_that);case CartItemAtIndexRemoved():
return removeItemAtIndex(_that);case CartItemAtIndexIncremented():
return incrementItemAtIndex(_that);case CartItemAtIndexDecremented():
return decrementItemAtIndex(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CartProductAdded value)?  addProduct,TResult? Function( CartProductDecremented value)?  decrementProduct,TResult? Function( CartQuantitySet value)?  setQuantity,TResult? Function( CartProductRemoved value)?  removeProduct,TResult? Function( CartCleared value)?  cleared,TResult? Function( CartCheckoutPressed value)?  checkoutPressed,TResult? Function( CartNewOrder value)?  newOrder,TResult? Function( CartOrderSwitched value)?  switchOrder,TResult? Function( CartOrderDeleted value)?  deleteOrder,TResult? Function( CartFacturaCompletaPressed value)?  facturaCompletaPressed,TResult? Function( CartClientSelected value)?  clientSelected,TResult? Function( CartClientSelectionCancelled value)?  clientSelectionCancelled,TResult? Function( CartPaymentConfirmed value)?  paymentConfirmed,TResult? Function( CartPaymentDismissed value)?  paymentDismissed,TResult? Function( CartProductWithComplementsAdded value)?  addProductWithComplements,TResult? Function( CartAdHocItemAdded value)?  addAdHocItem,TResult? Function( CartComplementRemoved value)?  removeComplement,TResult? Function( CartPriceOverridden value)?  overridePrice,TResult? Function( CartItemAtIndexRemoved value)?  removeItemAtIndex,TResult? Function( CartItemAtIndexIncremented value)?  incrementItemAtIndex,TResult? Function( CartItemAtIndexDecremented value)?  decrementItemAtIndex,}){
final _that = this;
switch (_that) {
case CartProductAdded() when addProduct != null:
return addProduct(_that);case CartProductDecremented() when decrementProduct != null:
return decrementProduct(_that);case CartQuantitySet() when setQuantity != null:
return setQuantity(_that);case CartProductRemoved() when removeProduct != null:
return removeProduct(_that);case CartCleared() when cleared != null:
return cleared(_that);case CartCheckoutPressed() when checkoutPressed != null:
return checkoutPressed(_that);case CartNewOrder() when newOrder != null:
return newOrder(_that);case CartOrderSwitched() when switchOrder != null:
return switchOrder(_that);case CartOrderDeleted() when deleteOrder != null:
return deleteOrder(_that);case CartFacturaCompletaPressed() when facturaCompletaPressed != null:
return facturaCompletaPressed(_that);case CartClientSelected() when clientSelected != null:
return clientSelected(_that);case CartClientSelectionCancelled() when clientSelectionCancelled != null:
return clientSelectionCancelled(_that);case CartPaymentConfirmed() when paymentConfirmed != null:
return paymentConfirmed(_that);case CartPaymentDismissed() when paymentDismissed != null:
return paymentDismissed(_that);case CartProductWithComplementsAdded() when addProductWithComplements != null:
return addProductWithComplements(_that);case CartAdHocItemAdded() when addAdHocItem != null:
return addAdHocItem(_that);case CartComplementRemoved() when removeComplement != null:
return removeComplement(_that);case CartPriceOverridden() when overridePrice != null:
return overridePrice(_that);case CartItemAtIndexRemoved() when removeItemAtIndex != null:
return removeItemAtIndex(_that);case CartItemAtIndexIncremented() when incrementItemAtIndex != null:
return incrementItemAtIndex(_that);case CartItemAtIndexDecremented() when decrementItemAtIndex != null:
return decrementItemAtIndex(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Product product)?  addProduct,TResult Function( String productId)?  decrementProduct,TResult Function( String productId,  int quantity)?  setQuantity,TResult Function( String productId)?  removeProduct,TResult Function()?  cleared,TResult Function()?  checkoutPressed,TResult Function()?  newOrder,TResult Function( int orderId)?  switchOrder,TResult Function( int orderId)?  deleteOrder,TResult Function()?  facturaCompletaPressed,TResult Function( String clientId)?  clientSelected,TResult Function()?  clientSelectionCancelled,TResult Function( List<PaymentEntry> payments)?  paymentConfirmed,TResult Function()?  paymentDismissed,TResult Function( Product product,  List<Complement> complements)?  addProductWithComplements,TResult Function( String name,  double price,  IvaType ivaType)?  addAdHocItem,TResult Function( int cartIndex,  String complementId)?  removeComplement,TResult Function( int cartIndex,  double newPrice)?  overridePrice,TResult Function( int cartIndex)?  removeItemAtIndex,TResult Function( int cartIndex,  int step)?  incrementItemAtIndex,TResult Function( int cartIndex,  int step)?  decrementItemAtIndex,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CartProductAdded() when addProduct != null:
return addProduct(_that.product);case CartProductDecremented() when decrementProduct != null:
return decrementProduct(_that.productId);case CartQuantitySet() when setQuantity != null:
return setQuantity(_that.productId,_that.quantity);case CartProductRemoved() when removeProduct != null:
return removeProduct(_that.productId);case CartCleared() when cleared != null:
return cleared();case CartCheckoutPressed() when checkoutPressed != null:
return checkoutPressed();case CartNewOrder() when newOrder != null:
return newOrder();case CartOrderSwitched() when switchOrder != null:
return switchOrder(_that.orderId);case CartOrderDeleted() when deleteOrder != null:
return deleteOrder(_that.orderId);case CartFacturaCompletaPressed() when facturaCompletaPressed != null:
return facturaCompletaPressed();case CartClientSelected() when clientSelected != null:
return clientSelected(_that.clientId);case CartClientSelectionCancelled() when clientSelectionCancelled != null:
return clientSelectionCancelled();case CartPaymentConfirmed() when paymentConfirmed != null:
return paymentConfirmed(_that.payments);case CartPaymentDismissed() when paymentDismissed != null:
return paymentDismissed();case CartProductWithComplementsAdded() when addProductWithComplements != null:
return addProductWithComplements(_that.product,_that.complements);case CartAdHocItemAdded() when addAdHocItem != null:
return addAdHocItem(_that.name,_that.price,_that.ivaType);case CartComplementRemoved() when removeComplement != null:
return removeComplement(_that.cartIndex,_that.complementId);case CartPriceOverridden() when overridePrice != null:
return overridePrice(_that.cartIndex,_that.newPrice);case CartItemAtIndexRemoved() when removeItemAtIndex != null:
return removeItemAtIndex(_that.cartIndex);case CartItemAtIndexIncremented() when incrementItemAtIndex != null:
return incrementItemAtIndex(_that.cartIndex,_that.step);case CartItemAtIndexDecremented() when decrementItemAtIndex != null:
return decrementItemAtIndex(_that.cartIndex,_that.step);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Product product)  addProduct,required TResult Function( String productId)  decrementProduct,required TResult Function( String productId,  int quantity)  setQuantity,required TResult Function( String productId)  removeProduct,required TResult Function()  cleared,required TResult Function()  checkoutPressed,required TResult Function()  newOrder,required TResult Function( int orderId)  switchOrder,required TResult Function( int orderId)  deleteOrder,required TResult Function()  facturaCompletaPressed,required TResult Function( String clientId)  clientSelected,required TResult Function()  clientSelectionCancelled,required TResult Function( List<PaymentEntry> payments)  paymentConfirmed,required TResult Function()  paymentDismissed,required TResult Function( Product product,  List<Complement> complements)  addProductWithComplements,required TResult Function( String name,  double price,  IvaType ivaType)  addAdHocItem,required TResult Function( int cartIndex,  String complementId)  removeComplement,required TResult Function( int cartIndex,  double newPrice)  overridePrice,required TResult Function( int cartIndex)  removeItemAtIndex,required TResult Function( int cartIndex,  int step)  incrementItemAtIndex,required TResult Function( int cartIndex,  int step)  decrementItemAtIndex,}) {final _that = this;
switch (_that) {
case CartProductAdded():
return addProduct(_that.product);case CartProductDecremented():
return decrementProduct(_that.productId);case CartQuantitySet():
return setQuantity(_that.productId,_that.quantity);case CartProductRemoved():
return removeProduct(_that.productId);case CartCleared():
return cleared();case CartCheckoutPressed():
return checkoutPressed();case CartNewOrder():
return newOrder();case CartOrderSwitched():
return switchOrder(_that.orderId);case CartOrderDeleted():
return deleteOrder(_that.orderId);case CartFacturaCompletaPressed():
return facturaCompletaPressed();case CartClientSelected():
return clientSelected(_that.clientId);case CartClientSelectionCancelled():
return clientSelectionCancelled();case CartPaymentConfirmed():
return paymentConfirmed(_that.payments);case CartPaymentDismissed():
return paymentDismissed();case CartProductWithComplementsAdded():
return addProductWithComplements(_that.product,_that.complements);case CartAdHocItemAdded():
return addAdHocItem(_that.name,_that.price,_that.ivaType);case CartComplementRemoved():
return removeComplement(_that.cartIndex,_that.complementId);case CartPriceOverridden():
return overridePrice(_that.cartIndex,_that.newPrice);case CartItemAtIndexRemoved():
return removeItemAtIndex(_that.cartIndex);case CartItemAtIndexIncremented():
return incrementItemAtIndex(_that.cartIndex,_that.step);case CartItemAtIndexDecremented():
return decrementItemAtIndex(_that.cartIndex,_that.step);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Product product)?  addProduct,TResult? Function( String productId)?  decrementProduct,TResult? Function( String productId,  int quantity)?  setQuantity,TResult? Function( String productId)?  removeProduct,TResult? Function()?  cleared,TResult? Function()?  checkoutPressed,TResult? Function()?  newOrder,TResult? Function( int orderId)?  switchOrder,TResult? Function( int orderId)?  deleteOrder,TResult? Function()?  facturaCompletaPressed,TResult? Function( String clientId)?  clientSelected,TResult? Function()?  clientSelectionCancelled,TResult? Function( List<PaymentEntry> payments)?  paymentConfirmed,TResult? Function()?  paymentDismissed,TResult? Function( Product product,  List<Complement> complements)?  addProductWithComplements,TResult? Function( String name,  double price,  IvaType ivaType)?  addAdHocItem,TResult? Function( int cartIndex,  String complementId)?  removeComplement,TResult? Function( int cartIndex,  double newPrice)?  overridePrice,TResult? Function( int cartIndex)?  removeItemAtIndex,TResult? Function( int cartIndex,  int step)?  incrementItemAtIndex,TResult? Function( int cartIndex,  int step)?  decrementItemAtIndex,}) {final _that = this;
switch (_that) {
case CartProductAdded() when addProduct != null:
return addProduct(_that.product);case CartProductDecremented() when decrementProduct != null:
return decrementProduct(_that.productId);case CartQuantitySet() when setQuantity != null:
return setQuantity(_that.productId,_that.quantity);case CartProductRemoved() when removeProduct != null:
return removeProduct(_that.productId);case CartCleared() when cleared != null:
return cleared();case CartCheckoutPressed() when checkoutPressed != null:
return checkoutPressed();case CartNewOrder() when newOrder != null:
return newOrder();case CartOrderSwitched() when switchOrder != null:
return switchOrder(_that.orderId);case CartOrderDeleted() when deleteOrder != null:
return deleteOrder(_that.orderId);case CartFacturaCompletaPressed() when facturaCompletaPressed != null:
return facturaCompletaPressed();case CartClientSelected() when clientSelected != null:
return clientSelected(_that.clientId);case CartClientSelectionCancelled() when clientSelectionCancelled != null:
return clientSelectionCancelled();case CartPaymentConfirmed() when paymentConfirmed != null:
return paymentConfirmed(_that.payments);case CartPaymentDismissed() when paymentDismissed != null:
return paymentDismissed();case CartProductWithComplementsAdded() when addProductWithComplements != null:
return addProductWithComplements(_that.product,_that.complements);case CartAdHocItemAdded() when addAdHocItem != null:
return addAdHocItem(_that.name,_that.price,_that.ivaType);case CartComplementRemoved() when removeComplement != null:
return removeComplement(_that.cartIndex,_that.complementId);case CartPriceOverridden() when overridePrice != null:
return overridePrice(_that.cartIndex,_that.newPrice);case CartItemAtIndexRemoved() when removeItemAtIndex != null:
return removeItemAtIndex(_that.cartIndex);case CartItemAtIndexIncremented() when incrementItemAtIndex != null:
return incrementItemAtIndex(_that.cartIndex,_that.step);case CartItemAtIndexDecremented() when decrementItemAtIndex != null:
return decrementItemAtIndex(_that.cartIndex,_that.step);case _:
  return null;

}
}

}

/// @nodoc


class CartProductAdded implements CartEvent {
  const CartProductAdded({required this.product});
  

 final  Product product;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartProductAddedCopyWith<CartProductAdded> get copyWith => _$CartProductAddedCopyWithImpl<CartProductAdded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartProductAdded&&(identical(other.product, product) || other.product == product));
}


@override
int get hashCode => Object.hash(runtimeType,product);

@override
String toString() {
  return 'CartEvent.addProduct(product: $product)';
}


}

/// @nodoc
abstract mixin class $CartProductAddedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartProductAddedCopyWith(CartProductAdded value, $Res Function(CartProductAdded) _then) = _$CartProductAddedCopyWithImpl;
@useResult
$Res call({
 Product product
});


$ProductCopyWith<$Res> get product;

}
/// @nodoc
class _$CartProductAddedCopyWithImpl<$Res>
    implements $CartProductAddedCopyWith<$Res> {
  _$CartProductAddedCopyWithImpl(this._self, this._then);

  final CartProductAdded _self;
  final $Res Function(CartProductAdded) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? product = null,}) {
  return _then(CartProductAdded(
product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product,
  ));
}

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res> get product {
  
  return $ProductCopyWith<$Res>(_self.product, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}

/// @nodoc


class CartProductDecremented implements CartEvent {
  const CartProductDecremented({required this.productId});
  

 final  String productId;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartProductDecrementedCopyWith<CartProductDecremented> get copyWith => _$CartProductDecrementedCopyWithImpl<CartProductDecremented>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartProductDecremented&&(identical(other.productId, productId) || other.productId == productId));
}


@override
int get hashCode => Object.hash(runtimeType,productId);

@override
String toString() {
  return 'CartEvent.decrementProduct(productId: $productId)';
}


}

/// @nodoc
abstract mixin class $CartProductDecrementedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartProductDecrementedCopyWith(CartProductDecremented value, $Res Function(CartProductDecremented) _then) = _$CartProductDecrementedCopyWithImpl;
@useResult
$Res call({
 String productId
});




}
/// @nodoc
class _$CartProductDecrementedCopyWithImpl<$Res>
    implements $CartProductDecrementedCopyWith<$Res> {
  _$CartProductDecrementedCopyWithImpl(this._self, this._then);

  final CartProductDecremented _self;
  final $Res Function(CartProductDecremented) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? productId = null,}) {
  return _then(CartProductDecremented(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CartQuantitySet implements CartEvent {
  const CartQuantitySet({required this.productId, required this.quantity});
  

 final  String productId;
 final  int quantity;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartQuantitySetCopyWith<CartQuantitySet> get copyWith => _$CartQuantitySetCopyWithImpl<CartQuantitySet>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartQuantitySet&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.quantity, quantity) || other.quantity == quantity));
}


@override
int get hashCode => Object.hash(runtimeType,productId,quantity);

@override
String toString() {
  return 'CartEvent.setQuantity(productId: $productId, quantity: $quantity)';
}


}

/// @nodoc
abstract mixin class $CartQuantitySetCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartQuantitySetCopyWith(CartQuantitySet value, $Res Function(CartQuantitySet) _then) = _$CartQuantitySetCopyWithImpl;
@useResult
$Res call({
 String productId, int quantity
});




}
/// @nodoc
class _$CartQuantitySetCopyWithImpl<$Res>
    implements $CartQuantitySetCopyWith<$Res> {
  _$CartQuantitySetCopyWithImpl(this._self, this._then);

  final CartQuantitySet _self;
  final $Res Function(CartQuantitySet) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? quantity = null,}) {
  return _then(CartQuantitySet(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CartProductRemoved implements CartEvent {
  const CartProductRemoved({required this.productId});
  

 final  String productId;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartProductRemovedCopyWith<CartProductRemoved> get copyWith => _$CartProductRemovedCopyWithImpl<CartProductRemoved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartProductRemoved&&(identical(other.productId, productId) || other.productId == productId));
}


@override
int get hashCode => Object.hash(runtimeType,productId);

@override
String toString() {
  return 'CartEvent.removeProduct(productId: $productId)';
}


}

/// @nodoc
abstract mixin class $CartProductRemovedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartProductRemovedCopyWith(CartProductRemoved value, $Res Function(CartProductRemoved) _then) = _$CartProductRemovedCopyWithImpl;
@useResult
$Res call({
 String productId
});




}
/// @nodoc
class _$CartProductRemovedCopyWithImpl<$Res>
    implements $CartProductRemovedCopyWith<$Res> {
  _$CartProductRemovedCopyWithImpl(this._self, this._then);

  final CartProductRemoved _self;
  final $Res Function(CartProductRemoved) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? productId = null,}) {
  return _then(CartProductRemoved(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CartCleared implements CartEvent {
  const CartCleared();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CartEvent.cleared()';
}


}




/// @nodoc


class CartCheckoutPressed implements CartEvent {
  const CartCheckoutPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartCheckoutPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CartEvent.checkoutPressed()';
}


}




/// @nodoc


class CartNewOrder implements CartEvent {
  const CartNewOrder();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartNewOrder);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CartEvent.newOrder()';
}


}




/// @nodoc


class CartOrderSwitched implements CartEvent {
  const CartOrderSwitched({required this.orderId});
  

 final  int orderId;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartOrderSwitchedCopyWith<CartOrderSwitched> get copyWith => _$CartOrderSwitchedCopyWithImpl<CartOrderSwitched>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartOrderSwitched&&(identical(other.orderId, orderId) || other.orderId == orderId));
}


@override
int get hashCode => Object.hash(runtimeType,orderId);

@override
String toString() {
  return 'CartEvent.switchOrder(orderId: $orderId)';
}


}

/// @nodoc
abstract mixin class $CartOrderSwitchedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartOrderSwitchedCopyWith(CartOrderSwitched value, $Res Function(CartOrderSwitched) _then) = _$CartOrderSwitchedCopyWithImpl;
@useResult
$Res call({
 int orderId
});




}
/// @nodoc
class _$CartOrderSwitchedCopyWithImpl<$Res>
    implements $CartOrderSwitchedCopyWith<$Res> {
  _$CartOrderSwitchedCopyWithImpl(this._self, this._then);

  final CartOrderSwitched _self;
  final $Res Function(CartOrderSwitched) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? orderId = null,}) {
  return _then(CartOrderSwitched(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CartOrderDeleted implements CartEvent {
  const CartOrderDeleted({required this.orderId});
  

 final  int orderId;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartOrderDeletedCopyWith<CartOrderDeleted> get copyWith => _$CartOrderDeletedCopyWithImpl<CartOrderDeleted>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartOrderDeleted&&(identical(other.orderId, orderId) || other.orderId == orderId));
}


@override
int get hashCode => Object.hash(runtimeType,orderId);

@override
String toString() {
  return 'CartEvent.deleteOrder(orderId: $orderId)';
}


}

/// @nodoc
abstract mixin class $CartOrderDeletedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartOrderDeletedCopyWith(CartOrderDeleted value, $Res Function(CartOrderDeleted) _then) = _$CartOrderDeletedCopyWithImpl;
@useResult
$Res call({
 int orderId
});




}
/// @nodoc
class _$CartOrderDeletedCopyWithImpl<$Res>
    implements $CartOrderDeletedCopyWith<$Res> {
  _$CartOrderDeletedCopyWithImpl(this._self, this._then);

  final CartOrderDeleted _self;
  final $Res Function(CartOrderDeleted) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? orderId = null,}) {
  return _then(CartOrderDeleted(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CartFacturaCompletaPressed implements CartEvent {
  const CartFacturaCompletaPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartFacturaCompletaPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CartEvent.facturaCompletaPressed()';
}


}




/// @nodoc


class CartClientSelected implements CartEvent {
  const CartClientSelected({required this.clientId});
  

 final  String clientId;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartClientSelectedCopyWith<CartClientSelected> get copyWith => _$CartClientSelectedCopyWithImpl<CartClientSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartClientSelected&&(identical(other.clientId, clientId) || other.clientId == clientId));
}


@override
int get hashCode => Object.hash(runtimeType,clientId);

@override
String toString() {
  return 'CartEvent.clientSelected(clientId: $clientId)';
}


}

/// @nodoc
abstract mixin class $CartClientSelectedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartClientSelectedCopyWith(CartClientSelected value, $Res Function(CartClientSelected) _then) = _$CartClientSelectedCopyWithImpl;
@useResult
$Res call({
 String clientId
});




}
/// @nodoc
class _$CartClientSelectedCopyWithImpl<$Res>
    implements $CartClientSelectedCopyWith<$Res> {
  _$CartClientSelectedCopyWithImpl(this._self, this._then);

  final CartClientSelected _self;
  final $Res Function(CartClientSelected) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? clientId = null,}) {
  return _then(CartClientSelected(
clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CartClientSelectionCancelled implements CartEvent {
  const CartClientSelectionCancelled();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartClientSelectionCancelled);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CartEvent.clientSelectionCancelled()';
}


}




/// @nodoc


class CartPaymentConfirmed implements CartEvent {
  const CartPaymentConfirmed({required final  List<PaymentEntry> payments}): _payments = payments;
  

 final  List<PaymentEntry> _payments;
 List<PaymentEntry> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}


/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartPaymentConfirmedCopyWith<CartPaymentConfirmed> get copyWith => _$CartPaymentConfirmedCopyWithImpl<CartPaymentConfirmed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartPaymentConfirmed&&const DeepCollectionEquality().equals(other._payments, _payments));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_payments));

@override
String toString() {
  return 'CartEvent.paymentConfirmed(payments: $payments)';
}


}

/// @nodoc
abstract mixin class $CartPaymentConfirmedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartPaymentConfirmedCopyWith(CartPaymentConfirmed value, $Res Function(CartPaymentConfirmed) _then) = _$CartPaymentConfirmedCopyWithImpl;
@useResult
$Res call({
 List<PaymentEntry> payments
});




}
/// @nodoc
class _$CartPaymentConfirmedCopyWithImpl<$Res>
    implements $CartPaymentConfirmedCopyWith<$Res> {
  _$CartPaymentConfirmedCopyWithImpl(this._self, this._then);

  final CartPaymentConfirmed _self;
  final $Res Function(CartPaymentConfirmed) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? payments = null,}) {
  return _then(CartPaymentConfirmed(
payments: null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<PaymentEntry>,
  ));
}


}

/// @nodoc


class CartPaymentDismissed implements CartEvent {
  const CartPaymentDismissed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartPaymentDismissed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CartEvent.paymentDismissed()';
}


}




/// @nodoc


class CartProductWithComplementsAdded implements CartEvent {
  const CartProductWithComplementsAdded({required this.product, required final  List<Complement> complements}): _complements = complements;
  

 final  Product product;
 final  List<Complement> _complements;
 List<Complement> get complements {
  if (_complements is EqualUnmodifiableListView) return _complements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_complements);
}


/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartProductWithComplementsAddedCopyWith<CartProductWithComplementsAdded> get copyWith => _$CartProductWithComplementsAddedCopyWithImpl<CartProductWithComplementsAdded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartProductWithComplementsAdded&&(identical(other.product, product) || other.product == product)&&const DeepCollectionEquality().equals(other._complements, _complements));
}


@override
int get hashCode => Object.hash(runtimeType,product,const DeepCollectionEquality().hash(_complements));

@override
String toString() {
  return 'CartEvent.addProductWithComplements(product: $product, complements: $complements)';
}


}

/// @nodoc
abstract mixin class $CartProductWithComplementsAddedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartProductWithComplementsAddedCopyWith(CartProductWithComplementsAdded value, $Res Function(CartProductWithComplementsAdded) _then) = _$CartProductWithComplementsAddedCopyWithImpl;
@useResult
$Res call({
 Product product, List<Complement> complements
});


$ProductCopyWith<$Res> get product;

}
/// @nodoc
class _$CartProductWithComplementsAddedCopyWithImpl<$Res>
    implements $CartProductWithComplementsAddedCopyWith<$Res> {
  _$CartProductWithComplementsAddedCopyWithImpl(this._self, this._then);

  final CartProductWithComplementsAdded _self;
  final $Res Function(CartProductWithComplementsAdded) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? product = null,Object? complements = null,}) {
  return _then(CartProductWithComplementsAdded(
product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product,complements: null == complements ? _self._complements : complements // ignore: cast_nullable_to_non_nullable
as List<Complement>,
  ));
}

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res> get product {
  
  return $ProductCopyWith<$Res>(_self.product, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}

/// @nodoc


class CartAdHocItemAdded implements CartEvent {
  const CartAdHocItemAdded({required this.name, required this.price, required this.ivaType});
  

 final  String name;
 final  double price;
 final  IvaType ivaType;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartAdHocItemAddedCopyWith<CartAdHocItemAdded> get copyWith => _$CartAdHocItemAddedCopyWithImpl<CartAdHocItemAdded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartAdHocItemAdded&&(identical(other.name, name) || other.name == name)&&(identical(other.price, price) || other.price == price)&&(identical(other.ivaType, ivaType) || other.ivaType == ivaType));
}


@override
int get hashCode => Object.hash(runtimeType,name,price,ivaType);

@override
String toString() {
  return 'CartEvent.addAdHocItem(name: $name, price: $price, ivaType: $ivaType)';
}


}

/// @nodoc
abstract mixin class $CartAdHocItemAddedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartAdHocItemAddedCopyWith(CartAdHocItemAdded value, $Res Function(CartAdHocItemAdded) _then) = _$CartAdHocItemAddedCopyWithImpl;
@useResult
$Res call({
 String name, double price, IvaType ivaType
});




}
/// @nodoc
class _$CartAdHocItemAddedCopyWithImpl<$Res>
    implements $CartAdHocItemAddedCopyWith<$Res> {
  _$CartAdHocItemAddedCopyWithImpl(this._self, this._then);

  final CartAdHocItemAdded _self;
  final $Res Function(CartAdHocItemAdded) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? price = null,Object? ivaType = null,}) {
  return _then(CartAdHocItemAdded(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as double,ivaType: null == ivaType ? _self.ivaType : ivaType // ignore: cast_nullable_to_non_nullable
as IvaType,
  ));
}


}

/// @nodoc


class CartComplementRemoved implements CartEvent {
  const CartComplementRemoved({required this.cartIndex, required this.complementId});
  

 final  int cartIndex;
 final  String complementId;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartComplementRemovedCopyWith<CartComplementRemoved> get copyWith => _$CartComplementRemovedCopyWithImpl<CartComplementRemoved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartComplementRemoved&&(identical(other.cartIndex, cartIndex) || other.cartIndex == cartIndex)&&(identical(other.complementId, complementId) || other.complementId == complementId));
}


@override
int get hashCode => Object.hash(runtimeType,cartIndex,complementId);

@override
String toString() {
  return 'CartEvent.removeComplement(cartIndex: $cartIndex, complementId: $complementId)';
}


}

/// @nodoc
abstract mixin class $CartComplementRemovedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartComplementRemovedCopyWith(CartComplementRemoved value, $Res Function(CartComplementRemoved) _then) = _$CartComplementRemovedCopyWithImpl;
@useResult
$Res call({
 int cartIndex, String complementId
});




}
/// @nodoc
class _$CartComplementRemovedCopyWithImpl<$Res>
    implements $CartComplementRemovedCopyWith<$Res> {
  _$CartComplementRemovedCopyWithImpl(this._self, this._then);

  final CartComplementRemoved _self;
  final $Res Function(CartComplementRemoved) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? cartIndex = null,Object? complementId = null,}) {
  return _then(CartComplementRemoved(
cartIndex: null == cartIndex ? _self.cartIndex : cartIndex // ignore: cast_nullable_to_non_nullable
as int,complementId: null == complementId ? _self.complementId : complementId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class CartPriceOverridden implements CartEvent {
  const CartPriceOverridden({required this.cartIndex, required this.newPrice});
  

 final  int cartIndex;
 final  double newPrice;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartPriceOverriddenCopyWith<CartPriceOverridden> get copyWith => _$CartPriceOverriddenCopyWithImpl<CartPriceOverridden>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartPriceOverridden&&(identical(other.cartIndex, cartIndex) || other.cartIndex == cartIndex)&&(identical(other.newPrice, newPrice) || other.newPrice == newPrice));
}


@override
int get hashCode => Object.hash(runtimeType,cartIndex,newPrice);

@override
String toString() {
  return 'CartEvent.overridePrice(cartIndex: $cartIndex, newPrice: $newPrice)';
}


}

/// @nodoc
abstract mixin class $CartPriceOverriddenCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartPriceOverriddenCopyWith(CartPriceOverridden value, $Res Function(CartPriceOverridden) _then) = _$CartPriceOverriddenCopyWithImpl;
@useResult
$Res call({
 int cartIndex, double newPrice
});




}
/// @nodoc
class _$CartPriceOverriddenCopyWithImpl<$Res>
    implements $CartPriceOverriddenCopyWith<$Res> {
  _$CartPriceOverriddenCopyWithImpl(this._self, this._then);

  final CartPriceOverridden _self;
  final $Res Function(CartPriceOverridden) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? cartIndex = null,Object? newPrice = null,}) {
  return _then(CartPriceOverridden(
cartIndex: null == cartIndex ? _self.cartIndex : cartIndex // ignore: cast_nullable_to_non_nullable
as int,newPrice: null == newPrice ? _self.newPrice : newPrice // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class CartItemAtIndexRemoved implements CartEvent {
  const CartItemAtIndexRemoved({required this.cartIndex});
  

 final  int cartIndex;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemAtIndexRemovedCopyWith<CartItemAtIndexRemoved> get copyWith => _$CartItemAtIndexRemovedCopyWithImpl<CartItemAtIndexRemoved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemAtIndexRemoved&&(identical(other.cartIndex, cartIndex) || other.cartIndex == cartIndex));
}


@override
int get hashCode => Object.hash(runtimeType,cartIndex);

@override
String toString() {
  return 'CartEvent.removeItemAtIndex(cartIndex: $cartIndex)';
}


}

/// @nodoc
abstract mixin class $CartItemAtIndexRemovedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartItemAtIndexRemovedCopyWith(CartItemAtIndexRemoved value, $Res Function(CartItemAtIndexRemoved) _then) = _$CartItemAtIndexRemovedCopyWithImpl;
@useResult
$Res call({
 int cartIndex
});




}
/// @nodoc
class _$CartItemAtIndexRemovedCopyWithImpl<$Res>
    implements $CartItemAtIndexRemovedCopyWith<$Res> {
  _$CartItemAtIndexRemovedCopyWithImpl(this._self, this._then);

  final CartItemAtIndexRemoved _self;
  final $Res Function(CartItemAtIndexRemoved) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? cartIndex = null,}) {
  return _then(CartItemAtIndexRemoved(
cartIndex: null == cartIndex ? _self.cartIndex : cartIndex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CartItemAtIndexIncremented implements CartEvent {
  const CartItemAtIndexIncremented({required this.cartIndex, required this.step});
  

 final  int cartIndex;
 final  int step;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemAtIndexIncrementedCopyWith<CartItemAtIndexIncremented> get copyWith => _$CartItemAtIndexIncrementedCopyWithImpl<CartItemAtIndexIncremented>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemAtIndexIncremented&&(identical(other.cartIndex, cartIndex) || other.cartIndex == cartIndex)&&(identical(other.step, step) || other.step == step));
}


@override
int get hashCode => Object.hash(runtimeType,cartIndex,step);

@override
String toString() {
  return 'CartEvent.incrementItemAtIndex(cartIndex: $cartIndex, step: $step)';
}


}

/// @nodoc
abstract mixin class $CartItemAtIndexIncrementedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartItemAtIndexIncrementedCopyWith(CartItemAtIndexIncremented value, $Res Function(CartItemAtIndexIncremented) _then) = _$CartItemAtIndexIncrementedCopyWithImpl;
@useResult
$Res call({
 int cartIndex, int step
});




}
/// @nodoc
class _$CartItemAtIndexIncrementedCopyWithImpl<$Res>
    implements $CartItemAtIndexIncrementedCopyWith<$Res> {
  _$CartItemAtIndexIncrementedCopyWithImpl(this._self, this._then);

  final CartItemAtIndexIncremented _self;
  final $Res Function(CartItemAtIndexIncremented) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? cartIndex = null,Object? step = null,}) {
  return _then(CartItemAtIndexIncremented(
cartIndex: null == cartIndex ? _self.cartIndex : cartIndex // ignore: cast_nullable_to_non_nullable
as int,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class CartItemAtIndexDecremented implements CartEvent {
  const CartItemAtIndexDecremented({required this.cartIndex, required this.step});
  

 final  int cartIndex;
 final  int step;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemAtIndexDecrementedCopyWith<CartItemAtIndexDecremented> get copyWith => _$CartItemAtIndexDecrementedCopyWithImpl<CartItemAtIndexDecremented>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItemAtIndexDecremented&&(identical(other.cartIndex, cartIndex) || other.cartIndex == cartIndex)&&(identical(other.step, step) || other.step == step));
}


@override
int get hashCode => Object.hash(runtimeType,cartIndex,step);

@override
String toString() {
  return 'CartEvent.decrementItemAtIndex(cartIndex: $cartIndex, step: $step)';
}


}

/// @nodoc
abstract mixin class $CartItemAtIndexDecrementedCopyWith<$Res> implements $CartEventCopyWith<$Res> {
  factory $CartItemAtIndexDecrementedCopyWith(CartItemAtIndexDecremented value, $Res Function(CartItemAtIndexDecremented) _then) = _$CartItemAtIndexDecrementedCopyWithImpl;
@useResult
$Res call({
 int cartIndex, int step
});




}
/// @nodoc
class _$CartItemAtIndexDecrementedCopyWithImpl<$Res>
    implements $CartItemAtIndexDecrementedCopyWith<$Res> {
  _$CartItemAtIndexDecrementedCopyWithImpl(this._self, this._then);

  final CartItemAtIndexDecremented _self;
  final $Res Function(CartItemAtIndexDecremented) _then;

/// Create a copy of CartEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? cartIndex = null,Object? step = null,}) {
  return _then(CartItemAtIndexDecremented(
cartIndex: null == cartIndex ? _self.cartIndex : cartIndex // ignore: cast_nullable_to_non_nullable
as int,step: null == step ? _self.step : step // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
