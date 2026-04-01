// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'complement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Complement {

 String get id; ComplementName get name; String get ticketName; Money get price; String get categoryId; int get sortOrder;
/// Create a copy of Complement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ComplementCopyWith<Complement> get copyWith => _$ComplementCopyWithImpl<Complement>(this as Complement, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Complement&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.ticketName, ticketName) || other.ticketName == ticketName)&&(identical(other.price, price) || other.price == price)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,ticketName,price,categoryId,sortOrder);

@override
String toString() {
  return 'Complement(id: $id, name: $name, ticketName: $ticketName, price: $price, categoryId: $categoryId, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class $ComplementCopyWith<$Res>  {
  factory $ComplementCopyWith(Complement value, $Res Function(Complement) _then) = _$ComplementCopyWithImpl;
@useResult
$Res call({
 String id, ComplementName name, String ticketName, Money price, String categoryId, int sortOrder
});


$ComplementNameCopyWith<$Res> get name;

}
/// @nodoc
class _$ComplementCopyWithImpl<$Res>
    implements $ComplementCopyWith<$Res> {
  _$ComplementCopyWithImpl(this._self, this._then);

  final Complement _self;
  final $Res Function(Complement) _then;

/// Create a copy of Complement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? ticketName = null,Object? price = null,Object? categoryId = null,Object? sortOrder = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as ComplementName,ticketName: null == ticketName ? _self.ticketName : ticketName // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of Complement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ComplementNameCopyWith<$Res> get name {
  
  return $ComplementNameCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}


/// Adds pattern-matching-related methods to [Complement].
extension ComplementPatterns on Complement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Complement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Complement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Complement value)  $default,){
final _that = this;
switch (_that) {
case _Complement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Complement value)?  $default,){
final _that = this;
switch (_that) {
case _Complement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  ComplementName name,  String ticketName,  Money price,  String categoryId,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Complement() when $default != null:
return $default(_that.id,_that.name,_that.ticketName,_that.price,_that.categoryId,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  ComplementName name,  String ticketName,  Money price,  String categoryId,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _Complement():
return $default(_that.id,_that.name,_that.ticketName,_that.price,_that.categoryId,_that.sortOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  ComplementName name,  String ticketName,  Money price,  String categoryId,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _Complement() when $default != null:
return $default(_that.id,_that.name,_that.ticketName,_that.price,_that.categoryId,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc


class _Complement implements Complement {
  const _Complement({required this.id, required this.name, required this.ticketName, required this.price, required this.categoryId, required this.sortOrder});
  

@override final  String id;
@override final  ComplementName name;
@override final  String ticketName;
@override final  Money price;
@override final  String categoryId;
@override final  int sortOrder;

/// Create a copy of Complement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ComplementCopyWith<_Complement> get copyWith => __$ComplementCopyWithImpl<_Complement>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Complement&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.ticketName, ticketName) || other.ticketName == ticketName)&&(identical(other.price, price) || other.price == price)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,ticketName,price,categoryId,sortOrder);

@override
String toString() {
  return 'Complement(id: $id, name: $name, ticketName: $ticketName, price: $price, categoryId: $categoryId, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$ComplementCopyWith<$Res> implements $ComplementCopyWith<$Res> {
  factory _$ComplementCopyWith(_Complement value, $Res Function(_Complement) _then) = __$ComplementCopyWithImpl;
@override @useResult
$Res call({
 String id, ComplementName name, String ticketName, Money price, String categoryId, int sortOrder
});


@override $ComplementNameCopyWith<$Res> get name;

}
/// @nodoc
class __$ComplementCopyWithImpl<$Res>
    implements _$ComplementCopyWith<$Res> {
  __$ComplementCopyWithImpl(this._self, this._then);

  final _Complement _self;
  final $Res Function(_Complement) _then;

/// Create a copy of Complement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? ticketName = null,Object? price = null,Object? categoryId = null,Object? sortOrder = null,}) {
  return _then(_Complement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as ComplementName,ticketName: null == ticketName ? _self.ticketName : ticketName // ignore: cast_nullable_to_non_nullable
as String,price: null == price ? _self.price : price // ignore: cast_nullable_to_non_nullable
as Money,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of Complement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ComplementNameCopyWith<$Res> get name {
  
  return $ComplementNameCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}
}

// dart format on
