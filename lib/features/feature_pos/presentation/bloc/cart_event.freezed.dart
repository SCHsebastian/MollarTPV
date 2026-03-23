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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CartProductAdded value)?  addProduct,TResult Function( CartProductDecremented value)?  decrementProduct,TResult Function( CartQuantitySet value)?  setQuantity,TResult Function( CartProductRemoved value)?  removeProduct,TResult Function( CartCleared value)?  cleared,TResult Function( CartCheckoutPressed value)?  checkoutPressed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CartProductAdded() when addProduct != null:
return addProduct(_that);case CartProductDecremented() when decrementProduct != null:
return decrementProduct(_that);case CartQuantitySet() when setQuantity != null:
return setQuantity(_that);case CartProductRemoved() when removeProduct != null:
return removeProduct(_that);case CartCleared() when cleared != null:
return cleared(_that);case CartCheckoutPressed() when checkoutPressed != null:
return checkoutPressed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CartProductAdded value)  addProduct,required TResult Function( CartProductDecremented value)  decrementProduct,required TResult Function( CartQuantitySet value)  setQuantity,required TResult Function( CartProductRemoved value)  removeProduct,required TResult Function( CartCleared value)  cleared,required TResult Function( CartCheckoutPressed value)  checkoutPressed,}){
final _that = this;
switch (_that) {
case CartProductAdded():
return addProduct(_that);case CartProductDecremented():
return decrementProduct(_that);case CartQuantitySet():
return setQuantity(_that);case CartProductRemoved():
return removeProduct(_that);case CartCleared():
return cleared(_that);case CartCheckoutPressed():
return checkoutPressed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CartProductAdded value)?  addProduct,TResult? Function( CartProductDecremented value)?  decrementProduct,TResult? Function( CartQuantitySet value)?  setQuantity,TResult? Function( CartProductRemoved value)?  removeProduct,TResult? Function( CartCleared value)?  cleared,TResult? Function( CartCheckoutPressed value)?  checkoutPressed,}){
final _that = this;
switch (_that) {
case CartProductAdded() when addProduct != null:
return addProduct(_that);case CartProductDecremented() when decrementProduct != null:
return decrementProduct(_that);case CartQuantitySet() when setQuantity != null:
return setQuantity(_that);case CartProductRemoved() when removeProduct != null:
return removeProduct(_that);case CartCleared() when cleared != null:
return cleared(_that);case CartCheckoutPressed() when checkoutPressed != null:
return checkoutPressed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Product product)?  addProduct,TResult Function( String productId)?  decrementProduct,TResult Function( String productId,  int quantity)?  setQuantity,TResult Function( String productId)?  removeProduct,TResult Function()?  cleared,TResult Function()?  checkoutPressed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CartProductAdded() when addProduct != null:
return addProduct(_that.product);case CartProductDecremented() when decrementProduct != null:
return decrementProduct(_that.productId);case CartQuantitySet() when setQuantity != null:
return setQuantity(_that.productId,_that.quantity);case CartProductRemoved() when removeProduct != null:
return removeProduct(_that.productId);case CartCleared() when cleared != null:
return cleared();case CartCheckoutPressed() when checkoutPressed != null:
return checkoutPressed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Product product)  addProduct,required TResult Function( String productId)  decrementProduct,required TResult Function( String productId,  int quantity)  setQuantity,required TResult Function( String productId)  removeProduct,required TResult Function()  cleared,required TResult Function()  checkoutPressed,}) {final _that = this;
switch (_that) {
case CartProductAdded():
return addProduct(_that.product);case CartProductDecremented():
return decrementProduct(_that.productId);case CartQuantitySet():
return setQuantity(_that.productId,_that.quantity);case CartProductRemoved():
return removeProduct(_that.productId);case CartCleared():
return cleared();case CartCheckoutPressed():
return checkoutPressed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Product product)?  addProduct,TResult? Function( String productId)?  decrementProduct,TResult? Function( String productId,  int quantity)?  setQuantity,TResult? Function( String productId)?  removeProduct,TResult? Function()?  cleared,TResult? Function()?  checkoutPressed,}) {final _that = this;
switch (_that) {
case CartProductAdded() when addProduct != null:
return addProduct(_that.product);case CartProductDecremented() when decrementProduct != null:
return decrementProduct(_that.productId);case CartQuantitySet() when setQuantity != null:
return setQuantity(_that.productId,_that.quantity);case CartProductRemoved() when removeProduct != null:
return removeProduct(_that.productId);case CartCleared() when cleared != null:
return cleared();case CartCheckoutPressed() when checkoutPressed != null:
return checkoutPressed();case _:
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




// dart format on
