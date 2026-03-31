// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Product {

 String get id;/// Nombre del producto.
 ProductName get name; String get ticketName;/// Precio de Venta al Público (PVP), impuestos incluidos.
 Money get pvp;/// Tipo de IVA aplicable.
 IvaType get ivaType; String? get categoryId; String? get imagePath; String? get barcode;
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductCopyWith<Product> get copyWith => _$ProductCopyWithImpl<Product>(this as Product, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Product&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.ticketName, ticketName) || other.ticketName == ticketName)&&(identical(other.pvp, pvp) || other.pvp == pvp)&&(identical(other.ivaType, ivaType) || other.ivaType == ivaType)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath)&&(identical(other.barcode, barcode) || other.barcode == barcode));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,ticketName,pvp,ivaType,categoryId,imagePath,barcode);

@override
String toString() {
  return 'Product(id: $id, name: $name, ticketName: $ticketName, pvp: $pvp, ivaType: $ivaType, categoryId: $categoryId, imagePath: $imagePath, barcode: $barcode)';
}


}

/// @nodoc
abstract mixin class $ProductCopyWith<$Res>  {
  factory $ProductCopyWith(Product value, $Res Function(Product) _then) = _$ProductCopyWithImpl;
@useResult
$Res call({
 String id, ProductName name, String ticketName, Money pvp, IvaType ivaType, String? categoryId, String? imagePath, String? barcode
});


$ProductNameCopyWith<$Res> get name;

}
/// @nodoc
class _$ProductCopyWithImpl<$Res>
    implements $ProductCopyWith<$Res> {
  _$ProductCopyWithImpl(this._self, this._then);

  final Product _self;
  final $Res Function(Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? ticketName = null,Object? pvp = null,Object? ivaType = null,Object? categoryId = freezed,Object? imagePath = freezed,Object? barcode = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as ProductName,ticketName: null == ticketName ? _self.ticketName : ticketName // ignore: cast_nullable_to_non_nullable
as String,pvp: null == pvp ? _self.pvp : pvp // ignore: cast_nullable_to_non_nullable
as Money,ivaType: null == ivaType ? _self.ivaType : ivaType // ignore: cast_nullable_to_non_nullable
as IvaType,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductNameCopyWith<$Res> get name {
  
  return $ProductNameCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}


/// Adds pattern-matching-related methods to [Product].
extension ProductPatterns on Product {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Product value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Product() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Product value)  $default,){
final _that = this;
switch (_that) {
case _Product():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Product value)?  $default,){
final _that = this;
switch (_that) {
case _Product() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ProductName name,  String ticketName,  Money pvp,  IvaType ivaType,  String? categoryId,  String? imagePath,  String? barcode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.name,_that.ticketName,_that.pvp,_that.ivaType,_that.categoryId,_that.imagePath,_that.barcode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ProductName name,  String ticketName,  Money pvp,  IvaType ivaType,  String? categoryId,  String? imagePath,  String? barcode)  $default,) {final _that = this;
switch (_that) {
case _Product():
return $default(_that.id,_that.name,_that.ticketName,_that.pvp,_that.ivaType,_that.categoryId,_that.imagePath,_that.barcode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ProductName name,  String ticketName,  Money pvp,  IvaType ivaType,  String? categoryId,  String? imagePath,  String? barcode)?  $default,) {final _that = this;
switch (_that) {
case _Product() when $default != null:
return $default(_that.id,_that.name,_that.ticketName,_that.pvp,_that.ivaType,_that.categoryId,_that.imagePath,_that.barcode);case _:
  return null;

}
}

}

/// @nodoc


class _Product extends Product {
  const _Product({required this.id, required this.name, required this.ticketName, required this.pvp, required this.ivaType, this.categoryId, this.imagePath, this.barcode}): super._();
  

@override final  String id;
/// Nombre del producto.
@override final  ProductName name;
@override final  String ticketName;
/// Precio de Venta al Público (PVP), impuestos incluidos.
@override final  Money pvp;
/// Tipo de IVA aplicable.
@override final  IvaType ivaType;
@override final  String? categoryId;
@override final  String? imagePath;
@override final  String? barcode;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductCopyWith<_Product> get copyWith => __$ProductCopyWithImpl<_Product>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Product&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.ticketName, ticketName) || other.ticketName == ticketName)&&(identical(other.pvp, pvp) || other.pvp == pvp)&&(identical(other.ivaType, ivaType) || other.ivaType == ivaType)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath)&&(identical(other.barcode, barcode) || other.barcode == barcode));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,ticketName,pvp,ivaType,categoryId,imagePath,barcode);

@override
String toString() {
  return 'Product(id: $id, name: $name, ticketName: $ticketName, pvp: $pvp, ivaType: $ivaType, categoryId: $categoryId, imagePath: $imagePath, barcode: $barcode)';
}


}

/// @nodoc
abstract mixin class _$ProductCopyWith<$Res> implements $ProductCopyWith<$Res> {
  factory _$ProductCopyWith(_Product value, $Res Function(_Product) _then) = __$ProductCopyWithImpl;
@override @useResult
$Res call({
 String id, ProductName name, String ticketName, Money pvp, IvaType ivaType, String? categoryId, String? imagePath, String? barcode
});


@override $ProductNameCopyWith<$Res> get name;

}
/// @nodoc
class __$ProductCopyWithImpl<$Res>
    implements _$ProductCopyWith<$Res> {
  __$ProductCopyWithImpl(this._self, this._then);

  final _Product _self;
  final $Res Function(_Product) _then;

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? ticketName = null,Object? pvp = null,Object? ivaType = null,Object? categoryId = freezed,Object? imagePath = freezed,Object? barcode = freezed,}) {
  return _then(_Product(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as ProductName,ticketName: null == ticketName ? _self.ticketName : ticketName // ignore: cast_nullable_to_non_nullable
as String,pvp: null == pvp ? _self.pvp : pvp // ignore: cast_nullable_to_non_nullable
as Money,ivaType: null == ivaType ? _self.ivaType : ivaType // ignore: cast_nullable_to_non_nullable
as IvaType,categoryId: freezed == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String?,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,barcode: freezed == barcode ? _self.barcode : barcode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of Product
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductNameCopyWith<$Res> get name {
  
  return $ProductNameCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}

// dart format on
