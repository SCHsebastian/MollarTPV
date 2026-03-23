// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProductEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ProductEvent()';
}


}

/// @nodoc
class $ProductEventCopyWith<$Res>  {
$ProductEventCopyWith(ProductEvent _, $Res Function(ProductEvent) __);
}


/// Adds pattern-matching-related methods to [ProductEvent].
extension ProductEventPatterns on ProductEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ProductsLoadRequested value)?  loadRequested,TResult Function( ProductsRefreshRequested value)?  refreshRequested,TResult Function( ProductCreateRequested value)?  createRequested,TResult Function( ProductUpdateRequested value)?  updateRequested,TResult Function( ProductDeleteRequested value)?  deleteRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ProductsLoadRequested() when loadRequested != null:
return loadRequested(_that);case ProductsRefreshRequested() when refreshRequested != null:
return refreshRequested(_that);case ProductCreateRequested() when createRequested != null:
return createRequested(_that);case ProductUpdateRequested() when updateRequested != null:
return updateRequested(_that);case ProductDeleteRequested() when deleteRequested != null:
return deleteRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ProductsLoadRequested value)  loadRequested,required TResult Function( ProductsRefreshRequested value)  refreshRequested,required TResult Function( ProductCreateRequested value)  createRequested,required TResult Function( ProductUpdateRequested value)  updateRequested,required TResult Function( ProductDeleteRequested value)  deleteRequested,}){
final _that = this;
switch (_that) {
case ProductsLoadRequested():
return loadRequested(_that);case ProductsRefreshRequested():
return refreshRequested(_that);case ProductCreateRequested():
return createRequested(_that);case ProductUpdateRequested():
return updateRequested(_that);case ProductDeleteRequested():
return deleteRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ProductsLoadRequested value)?  loadRequested,TResult? Function( ProductsRefreshRequested value)?  refreshRequested,TResult? Function( ProductCreateRequested value)?  createRequested,TResult? Function( ProductUpdateRequested value)?  updateRequested,TResult? Function( ProductDeleteRequested value)?  deleteRequested,}){
final _that = this;
switch (_that) {
case ProductsLoadRequested() when loadRequested != null:
return loadRequested(_that);case ProductsRefreshRequested() when refreshRequested != null:
return refreshRequested(_that);case ProductCreateRequested() when createRequested != null:
return createRequested(_that);case ProductUpdateRequested() when updateRequested != null:
return updateRequested(_that);case ProductDeleteRequested() when deleteRequested != null:
return deleteRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? categoryId)?  loadRequested,TResult Function()?  refreshRequested,TResult Function( String name,  double pvp,  IvaType ivaType,  String? ticketName,  String? categoryId,  String? imagePath,  String? barcode)?  createRequested,TResult Function( Product product)?  updateRequested,TResult Function( String productId)?  deleteRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ProductsLoadRequested() when loadRequested != null:
return loadRequested(_that.categoryId);case ProductsRefreshRequested() when refreshRequested != null:
return refreshRequested();case ProductCreateRequested() when createRequested != null:
return createRequested(_that.name,_that.pvp,_that.ivaType,_that.ticketName,_that.categoryId,_that.imagePath,_that.barcode);case ProductUpdateRequested() when updateRequested != null:
return updateRequested(_that.product);case ProductDeleteRequested() when deleteRequested != null:
return deleteRequested(_that.productId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? categoryId)  loadRequested,required TResult Function()  refreshRequested,required TResult Function( String name,  double pvp,  IvaType ivaType,  String? ticketName,  String? categoryId,  String? imagePath,  String? barcode)  createRequested,required TResult Function( Product product)  updateRequested,required TResult Function( String productId)  deleteRequested,}) {final _that = this;
switch (_that) {
case ProductsLoadRequested():
return loadRequested(_that.categoryId);case ProductsRefreshRequested():
return refreshRequested();case ProductCreateRequested():
return createRequested(_that.name,_that.pvp,_that.ivaType,_that.ticketName,_that.categoryId,_that.imagePath,_that.barcode);case ProductUpdateRequested():
return updateRequested(_that.product);case ProductDeleteRequested():
return deleteRequested(_that.productId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? categoryId)?  loadRequested,TResult? Function()?  refreshRequested,TResult? Function( String name,  double pvp,  IvaType ivaType,  String? ticketName,  String? categoryId,  String? imagePath,  String? barcode)?  createRequested,TResult? Function( Product product)?  updateRequested,TResult? Function( String productId)?  deleteRequested,}) {final _that = this;
switch (_that) {
case ProductsLoadRequested() when loadRequested != null:
return loadRequested(_that.categoryId);case ProductsRefreshRequested() when refreshRequested != null:
return refreshRequested();case ProductCreateRequested() when createRequested != null:
return createRequested(_that.name,_that.pvp,_that.ivaType,_that.ticketName,_that.categoryId,_that.imagePath,_that.barcode);case ProductUpdateRequested() when updateRequested != null:
return updateRequested(_that.product);case ProductDeleteRequested() when deleteRequested != null:
return deleteRequested(_that.productId);case _:
  return null;

}
}

}

/// @nodoc


class ProductsLoadRequested implements ProductEvent {
  const ProductsLoadRequested({this.categoryId});
  

 final  String? categoryId;

/// Create a copy of ProductEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductsLoadRequestedCopyWith<ProductsLoadRequested> get copyWith => _$ProductsLoadRequestedCopyWithImpl<ProductsLoadRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductsLoadRequested&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId));
}


@override
int get hashCode => Object.hash(runtimeType,categoryId);

@override
String toString() {
  return 'ProductEvent.loadRequested(categoryId: $categoryId)';
}


}

/// @nodoc
abstract mixin class $ProductsLoadRequestedCopyWith<$Res> implements $ProductEventCopyWith<$Res> {
  factory $ProductsLoadRequestedCopyWith(ProductsLoadRequested value, $Res Function(ProductsLoadRequested) _then) = _$ProductsLoadRequestedCopyWithImpl;
@useResult
$Res call({
 String? categoryId
});




}
/// @nodoc
class _$ProductsLoadRequestedCopyWithImpl<$Res>
    implements $ProductsLoadRequestedCopyWith<$Res> {
  _$ProductsLoadRequestedCopyWithImpl(this._self, this._then);

  final ProductsLoadRequested _self;
  final $Res Function(ProductsLoadRequested) _then;

/// Create a copy of ProductEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? categoryId = freezed,}) {
  return _then(ProductsLoadRequested(
categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ProductsRefreshRequested implements ProductEvent {
  const ProductsRefreshRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductsRefreshRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ProductEvent.refreshRequested()';
}


}




/// @nodoc


class ProductCreateRequested implements ProductEvent {
  const ProductCreateRequested({required this.name, required this.pvp, required this.ivaType, this.ticketName, this.categoryId, this.imagePath, this.barcode});
  

 final  String name;
 final  double pvp;
 final  IvaType ivaType;
 final  String? ticketName;
 final  String? categoryId;
 final  String? imagePath;
 final  String? barcode;

/// Create a copy of ProductEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCreateRequestedCopyWith<ProductCreateRequested> get copyWith => _$ProductCreateRequestedCopyWithImpl<ProductCreateRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductCreateRequested&&(identical(other.name, name) || other.name == name)&&(identical(other.pvp, pvp) || other.pvp == pvp)&&(identical(other.ivaType, ivaType) || other.ivaType == ivaType)&&(identical(other.ticketName, ticketName) || other.ticketName == ticketName)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath)&&(identical(other.barcode, barcode) || other.barcode == barcode));
}


@override
int get hashCode => Object.hash(runtimeType,name,pvp,ivaType,ticketName,categoryId,imagePath,barcode);

@override
String toString() {
  return 'ProductEvent.createRequested(name: $name, pvp: $pvp, ivaType: $ivaType, ticketName: $ticketName, categoryId: $categoryId, imagePath: $imagePath, barcode: $barcode)';
}


}

/// @nodoc
abstract mixin class $ProductCreateRequestedCopyWith<$Res> implements $ProductEventCopyWith<$Res> {
  factory $ProductCreateRequestedCopyWith(ProductCreateRequested value, $Res Function(ProductCreateRequested) _then) = _$ProductCreateRequestedCopyWithImpl;
@useResult
$Res call({
 String name, double pvp, IvaType ivaType, String? ticketName, String? categoryId, String? imagePath, String? barcode
});




}
/// @nodoc
class _$ProductCreateRequestedCopyWithImpl<$Res>
    implements $ProductCreateRequestedCopyWith<$Res> {
  _$ProductCreateRequestedCopyWithImpl(this._self, this._then);

  final ProductCreateRequested _self;
  final $Res Function(ProductCreateRequested) _then;

/// Create a copy of ProductEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? pvp = null,Object? ivaType = null,Object? ticketName = freezed,Object? categoryId = freezed,Object? imagePath = freezed,Object? barcode = freezed,}) {
  return _then(ProductCreateRequested(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,pvp: null == pvp ? _self.pvp : pvp // ignore: cast_nullable_to_non_nullable
as double,ivaType: null == ivaType ? _self.ivaType : ivaType // ignore: cast_nullable_to_non_nullable
as IvaType,ticketName: freezed == ticketName ? _self.ticketName : ticketName // ignore: cast_nullable_to_non_nullable
as String?,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ProductUpdateRequested implements ProductEvent {
  const ProductUpdateRequested({required this.product});
  

 final  Product product;

/// Create a copy of ProductEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductUpdateRequestedCopyWith<ProductUpdateRequested> get copyWith => _$ProductUpdateRequestedCopyWithImpl<ProductUpdateRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductUpdateRequested&&(identical(other.product, product) || other.product == product));
}


@override
int get hashCode => Object.hash(runtimeType,product);

@override
String toString() {
  return 'ProductEvent.updateRequested(product: $product)';
}


}

/// @nodoc
abstract mixin class $ProductUpdateRequestedCopyWith<$Res> implements $ProductEventCopyWith<$Res> {
  factory $ProductUpdateRequestedCopyWith(ProductUpdateRequested value, $Res Function(ProductUpdateRequested) _then) = _$ProductUpdateRequestedCopyWithImpl;
@useResult
$Res call({
 Product product
});


$ProductCopyWith<$Res> get product;

}
/// @nodoc
class _$ProductUpdateRequestedCopyWithImpl<$Res>
    implements $ProductUpdateRequestedCopyWith<$Res> {
  _$ProductUpdateRequestedCopyWithImpl(this._self, this._then);

  final ProductUpdateRequested _self;
  final $Res Function(ProductUpdateRequested) _then;

/// Create a copy of ProductEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? product = null,}) {
  return _then(ProductUpdateRequested(
product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as Product,
  ));
}

/// Create a copy of ProductEvent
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


class ProductDeleteRequested implements ProductEvent {
  const ProductDeleteRequested({required this.productId});
  

 final  String productId;

/// Create a copy of ProductEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductDeleteRequestedCopyWith<ProductDeleteRequested> get copyWith => _$ProductDeleteRequestedCopyWithImpl<ProductDeleteRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductDeleteRequested&&(identical(other.productId, productId) || other.productId == productId));
}


@override
int get hashCode => Object.hash(runtimeType,productId);

@override
String toString() {
  return 'ProductEvent.deleteRequested(productId: $productId)';
}


}

/// @nodoc
abstract mixin class $ProductDeleteRequestedCopyWith<$Res> implements $ProductEventCopyWith<$Res> {
  factory $ProductDeleteRequestedCopyWith(ProductDeleteRequested value, $Res Function(ProductDeleteRequested) _then) = _$ProductDeleteRequestedCopyWithImpl;
@useResult
$Res call({
 String productId
});




}
/// @nodoc
class _$ProductDeleteRequestedCopyWithImpl<$Res>
    implements $ProductDeleteRequestedCopyWith<$Res> {
  _$ProductDeleteRequestedCopyWithImpl(this._self, this._then);

  final ProductDeleteRequested _self;
  final $Res Function(ProductDeleteRequested) _then;

/// Create a copy of ProductEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? productId = null,}) {
  return _then(ProductDeleteRequested(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
