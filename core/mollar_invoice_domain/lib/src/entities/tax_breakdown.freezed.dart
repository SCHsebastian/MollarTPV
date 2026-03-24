// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tax_breakdown.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TaxBreakdown {

/// IVA type (general, reducido, superreducido, exento).
 IvaType get ivaType;/// Tax rate as percentage (21.0, 10.0, 4.0, 0.0).
 double get tipoImpositivo;/// Net amount (total before tax) for this rate group.
 double get baseImponible;/// Tax amount for this rate group.
 double get cuotaIva;
/// Create a copy of TaxBreakdown
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaxBreakdownCopyWith<TaxBreakdown> get copyWith => _$TaxBreakdownCopyWithImpl<TaxBreakdown>(this as TaxBreakdown, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaxBreakdown&&(identical(other.ivaType, ivaType) || other.ivaType == ivaType)&&(identical(other.tipoImpositivo, tipoImpositivo) || other.tipoImpositivo == tipoImpositivo)&&(identical(other.baseImponible, baseImponible) || other.baseImponible == baseImponible)&&(identical(other.cuotaIva, cuotaIva) || other.cuotaIva == cuotaIva));
}


@override
int get hashCode => Object.hash(runtimeType,ivaType,tipoImpositivo,baseImponible,cuotaIva);

@override
String toString() {
  return 'TaxBreakdown(ivaType: $ivaType, tipoImpositivo: $tipoImpositivo, baseImponible: $baseImponible, cuotaIva: $cuotaIva)';
}


}

/// @nodoc
abstract mixin class $TaxBreakdownCopyWith<$Res>  {
  factory $TaxBreakdownCopyWith(TaxBreakdown value, $Res Function(TaxBreakdown) _then) = _$TaxBreakdownCopyWithImpl;
@useResult
$Res call({
 IvaType ivaType, double tipoImpositivo, double baseImponible, double cuotaIva
});




}
/// @nodoc
class _$TaxBreakdownCopyWithImpl<$Res>
    implements $TaxBreakdownCopyWith<$Res> {
  _$TaxBreakdownCopyWithImpl(this._self, this._then);

  final TaxBreakdown _self;
  final $Res Function(TaxBreakdown) _then;

/// Create a copy of TaxBreakdown
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ivaType = null,Object? tipoImpositivo = null,Object? baseImponible = null,Object? cuotaIva = null,}) {
  return _then(_self.copyWith(
ivaType: null == ivaType ? _self.ivaType : ivaType // ignore: cast_nullable_to_non_nullable
as IvaType,tipoImpositivo: null == tipoImpositivo ? _self.tipoImpositivo : tipoImpositivo // ignore: cast_nullable_to_non_nullable
as double,baseImponible: null == baseImponible ? _self.baseImponible : baseImponible // ignore: cast_nullable_to_non_nullable
as double,cuotaIva: null == cuotaIva ? _self.cuotaIva : cuotaIva // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [TaxBreakdown].
extension TaxBreakdownPatterns on TaxBreakdown {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaxBreakdown value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaxBreakdown() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaxBreakdown value)  $default,){
final _that = this;
switch (_that) {
case _TaxBreakdown():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaxBreakdown value)?  $default,){
final _that = this;
switch (_that) {
case _TaxBreakdown() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( IvaType ivaType,  double tipoImpositivo,  double baseImponible,  double cuotaIva)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaxBreakdown() when $default != null:
return $default(_that.ivaType,_that.tipoImpositivo,_that.baseImponible,_that.cuotaIva);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( IvaType ivaType,  double tipoImpositivo,  double baseImponible,  double cuotaIva)  $default,) {final _that = this;
switch (_that) {
case _TaxBreakdown():
return $default(_that.ivaType,_that.tipoImpositivo,_that.baseImponible,_that.cuotaIva);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( IvaType ivaType,  double tipoImpositivo,  double baseImponible,  double cuotaIva)?  $default,) {final _that = this;
switch (_that) {
case _TaxBreakdown() when $default != null:
return $default(_that.ivaType,_that.tipoImpositivo,_that.baseImponible,_that.cuotaIva);case _:
  return null;

}
}

}

/// @nodoc


class _TaxBreakdown implements TaxBreakdown {
  const _TaxBreakdown({required this.ivaType, required this.tipoImpositivo, required this.baseImponible, required this.cuotaIva});
  

/// IVA type (general, reducido, superreducido, exento).
@override final  IvaType ivaType;
/// Tax rate as percentage (21.0, 10.0, 4.0, 0.0).
@override final  double tipoImpositivo;
/// Net amount (total before tax) for this rate group.
@override final  double baseImponible;
/// Tax amount for this rate group.
@override final  double cuotaIva;

/// Create a copy of TaxBreakdown
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaxBreakdownCopyWith<_TaxBreakdown> get copyWith => __$TaxBreakdownCopyWithImpl<_TaxBreakdown>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaxBreakdown&&(identical(other.ivaType, ivaType) || other.ivaType == ivaType)&&(identical(other.tipoImpositivo, tipoImpositivo) || other.tipoImpositivo == tipoImpositivo)&&(identical(other.baseImponible, baseImponible) || other.baseImponible == baseImponible)&&(identical(other.cuotaIva, cuotaIva) || other.cuotaIva == cuotaIva));
}


@override
int get hashCode => Object.hash(runtimeType,ivaType,tipoImpositivo,baseImponible,cuotaIva);

@override
String toString() {
  return 'TaxBreakdown(ivaType: $ivaType, tipoImpositivo: $tipoImpositivo, baseImponible: $baseImponible, cuotaIva: $cuotaIva)';
}


}

/// @nodoc
abstract mixin class _$TaxBreakdownCopyWith<$Res> implements $TaxBreakdownCopyWith<$Res> {
  factory _$TaxBreakdownCopyWith(_TaxBreakdown value, $Res Function(_TaxBreakdown) _then) = __$TaxBreakdownCopyWithImpl;
@override @useResult
$Res call({
 IvaType ivaType, double tipoImpositivo, double baseImponible, double cuotaIva
});




}
/// @nodoc
class __$TaxBreakdownCopyWithImpl<$Res>
    implements _$TaxBreakdownCopyWith<$Res> {
  __$TaxBreakdownCopyWithImpl(this._self, this._then);

  final _TaxBreakdown _self;
  final $Res Function(_TaxBreakdown) _then;

/// Create a copy of TaxBreakdown
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ivaType = null,Object? tipoImpositivo = null,Object? baseImponible = null,Object? cuotaIva = null,}) {
  return _then(_TaxBreakdown(
ivaType: null == ivaType ? _self.ivaType : ivaType // ignore: cast_nullable_to_non_nullable
as IvaType,tipoImpositivo: null == tipoImpositivo ? _self.tipoImpositivo : tipoImpositivo // ignore: cast_nullable_to_non_nullable
as double,baseImponible: null == baseImponible ? _self.baseImponible : baseImponible // ignore: cast_nullable_to_non_nullable
as double,cuotaIva: null == cuotaIva ? _self.cuotaIva : cuotaIva // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
