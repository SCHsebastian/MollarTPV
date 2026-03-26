// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CartItem {

 int get quantity;/// The catalog product. Null for ad-hoc items.
 Product? get product;/// Name for ad-hoc items (when product is null).
 String? get adHocName;/// Price for ad-hoc items (when product is null).
 double? get adHocPrice;/// IVA type for ad-hoc items (when product is null).
 IvaType? get adHocIvaType;/// Optional price override for catalog products.
 double? get priceOverride;/// Selected complements for this item. Empty = no extras.
 List<Complement> get complements;
/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartItemCopyWith<CartItem> get copyWith => _$CartItemCopyWithImpl<CartItem>(this as CartItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartItem&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.product, product) || other.product == product)&&(identical(other.adHocName, adHocName) || other.adHocName == adHocName)&&(identical(other.adHocPrice, adHocPrice) || other.adHocPrice == adHocPrice)&&(identical(other.adHocIvaType, adHocIvaType) || other.adHocIvaType == adHocIvaType)&&(identical(other.priceOverride, priceOverride) || other.priceOverride == priceOverride)&&const DeepCollectionEquality().equals(other.complements, complements));
}


@override
int get hashCode => Object.hash(runtimeType,quantity,product,adHocName,adHocPrice,adHocIvaType,priceOverride,const DeepCollectionEquality().hash(complements));

@override
String toString() {
  return 'CartItem(quantity: $quantity, product: $product, adHocName: $adHocName, adHocPrice: $adHocPrice, adHocIvaType: $adHocIvaType, priceOverride: $priceOverride, complements: $complements)';
}


}

/// @nodoc
abstract mixin class $CartItemCopyWith<$Res>  {
  factory $CartItemCopyWith(CartItem value, $Res Function(CartItem) _then) = _$CartItemCopyWithImpl;
@useResult
$Res call({
 int quantity, Product? product, String? adHocName, double? adHocPrice, IvaType? adHocIvaType, double? priceOverride, List<Complement> complements
});


$ProductCopyWith<$Res>? get product;

}
/// @nodoc
class _$CartItemCopyWithImpl<$Res>
    implements $CartItemCopyWith<$Res> {
  _$CartItemCopyWithImpl(this._self, this._then);

  final CartItem _self;
  final $Res Function(CartItem) _then;

/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? quantity = null,Object? product = freezed,Object? adHocName = freezed,Object? adHocPrice = freezed,Object? adHocIvaType = freezed,Object? priceOverride = freezed,Object? complements = null,}) {
  return _then(_self.copyWith(
quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,product: freezed == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product?,adHocName: freezed == adHocName ? _self.adHocName : adHocName // ignore: cast_nullable_to_non_nullable
as String?,adHocPrice: freezed == adHocPrice ? _self.adHocPrice : adHocPrice // ignore: cast_nullable_to_non_nullable
as double?,adHocIvaType: freezed == adHocIvaType ? _self.adHocIvaType : adHocIvaType // ignore: cast_nullable_to_non_nullable
as IvaType?,priceOverride: freezed == priceOverride ? _self.priceOverride : priceOverride // ignore: cast_nullable_to_non_nullable
as double?,complements: null == complements ? _self.complements : complements // ignore: cast_nullable_to_non_nullable
as List<Complement>,
  ));
}
/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res>? get product {
    if (_self.product == null) {
    return null;
  }

  return $ProductCopyWith<$Res>(_self.product!, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// Adds pattern-matching-related methods to [CartItem].
extension CartItemPatterns on CartItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartItem() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartItem value)  $default,){
final _that = this;
switch (_that) {
case _CartItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartItem value)?  $default,){
final _that = this;
switch (_that) {
case _CartItem() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int quantity,  Product? product,  String? adHocName,  double? adHocPrice,  IvaType? adHocIvaType,  double? priceOverride,  List<Complement> complements)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartItem() when $default != null:
return $default(_that.quantity,_that.product,_that.adHocName,_that.adHocPrice,_that.adHocIvaType,_that.priceOverride,_that.complements);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int quantity,  Product? product,  String? adHocName,  double? adHocPrice,  IvaType? adHocIvaType,  double? priceOverride,  List<Complement> complements)  $default,) {final _that = this;
switch (_that) {
case _CartItem():
return $default(_that.quantity,_that.product,_that.adHocName,_that.adHocPrice,_that.adHocIvaType,_that.priceOverride,_that.complements);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int quantity,  Product? product,  String? adHocName,  double? adHocPrice,  IvaType? adHocIvaType,  double? priceOverride,  List<Complement> complements)?  $default,) {final _that = this;
switch (_that) {
case _CartItem() when $default != null:
return $default(_that.quantity,_that.product,_that.adHocName,_that.adHocPrice,_that.adHocIvaType,_that.priceOverride,_that.complements);case _:
  return null;

}
}

}

/// @nodoc


class _CartItem extends CartItem {
  const _CartItem({required this.quantity, this.product, this.adHocName, this.adHocPrice, this.adHocIvaType, this.priceOverride, final  List<Complement> complements = const []}): _complements = complements,super._();
  

@override final  int quantity;
/// The catalog product. Null for ad-hoc items.
@override final  Product? product;
/// Name for ad-hoc items (when product is null).
@override final  String? adHocName;
/// Price for ad-hoc items (when product is null).
@override final  double? adHocPrice;
/// IVA type for ad-hoc items (when product is null).
@override final  IvaType? adHocIvaType;
/// Optional price override for catalog products.
@override final  double? priceOverride;
/// Selected complements for this item. Empty = no extras.
 final  List<Complement> _complements;
/// Selected complements for this item. Empty = no extras.
@override@JsonKey() List<Complement> get complements {
  if (_complements is EqualUnmodifiableListView) return _complements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_complements);
}


/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartItemCopyWith<_CartItem> get copyWith => __$CartItemCopyWithImpl<_CartItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartItem&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.product, product) || other.product == product)&&(identical(other.adHocName, adHocName) || other.adHocName == adHocName)&&(identical(other.adHocPrice, adHocPrice) || other.adHocPrice == adHocPrice)&&(identical(other.adHocIvaType, adHocIvaType) || other.adHocIvaType == adHocIvaType)&&(identical(other.priceOverride, priceOverride) || other.priceOverride == priceOverride)&&const DeepCollectionEquality().equals(other._complements, _complements));
}


@override
int get hashCode => Object.hash(runtimeType,quantity,product,adHocName,adHocPrice,adHocIvaType,priceOverride,const DeepCollectionEquality().hash(_complements));

@override
String toString() {
  return 'CartItem(quantity: $quantity, product: $product, adHocName: $adHocName, adHocPrice: $adHocPrice, adHocIvaType: $adHocIvaType, priceOverride: $priceOverride, complements: $complements)';
}


}

/// @nodoc
abstract mixin class _$CartItemCopyWith<$Res> implements $CartItemCopyWith<$Res> {
  factory _$CartItemCopyWith(_CartItem value, $Res Function(_CartItem) _then) = __$CartItemCopyWithImpl;
@override @useResult
$Res call({
 int quantity, Product? product, String? adHocName, double? adHocPrice, IvaType? adHocIvaType, double? priceOverride, List<Complement> complements
});


@override $ProductCopyWith<$Res>? get product;

}
/// @nodoc
class __$CartItemCopyWithImpl<$Res>
    implements _$CartItemCopyWith<$Res> {
  __$CartItemCopyWithImpl(this._self, this._then);

  final _CartItem _self;
  final $Res Function(_CartItem) _then;

/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? quantity = null,Object? product = freezed,Object? adHocName = freezed,Object? adHocPrice = freezed,Object? adHocIvaType = freezed,Object? priceOverride = freezed,Object? complements = null,}) {
  return _then(_CartItem(
quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,product: freezed == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product?,adHocName: freezed == adHocName ? _self.adHocName : adHocName // ignore: cast_nullable_to_non_nullable
as String?,adHocPrice: freezed == adHocPrice ? _self.adHocPrice : adHocPrice // ignore: cast_nullable_to_non_nullable
as double?,adHocIvaType: freezed == adHocIvaType ? _self.adHocIvaType : adHocIvaType // ignore: cast_nullable_to_non_nullable
as IvaType?,priceOverride: freezed == priceOverride ? _self.priceOverride : priceOverride // ignore: cast_nullable_to_non_nullable
as double?,complements: null == complements ? _self._complements : complements // ignore: cast_nullable_to_non_nullable
as List<Complement>,
  ));
}

/// Create a copy of CartItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductCopyWith<$Res>? get product {
    if (_self.product == null) {
    return null;
  }

  return $ProductCopyWith<$Res>(_self.product!, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}

// dart format on
