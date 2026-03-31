// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'business_config.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BusinessConfig {

/// NIF/CIF del negocio emisor.
 SpanishTaxId get nif;/// Nombre o razón social del negocio.
 String get nombreRazon;/// Nombre comercial (opcional, para mostrar en facturas).
 String? get nombreComercial;/// Dirección fiscal: calle y número.
 String get street;/// Código postal.
 String get postalCode;/// Municipio.
 String get city;/// Provincia (código INE de 2 dígitos).
 Province get province;/// Código de país ISO 3166-1 alpha-2.
 String get countryCode;/// Serie para numeración de facturas (e.g., "A", "AF2").
 InvoiceSeries get invoiceSeriesPrefix;/// Número de instalación del sistema de facturación.
 String get installationNumber;/// Identificador del software de facturación.
 String get softwareId;/// Versión del software de facturación.
 String get softwareVersion;/// Nombre del software de facturación.
 String get softwareName;/// Identificador de red (opcional, para sistemas conectados).
 String? get networkId;
/// Create a copy of BusinessConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessConfigCopyWith<BusinessConfig> get copyWith => _$BusinessConfigCopyWithImpl<BusinessConfig>(this as BusinessConfig, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessConfig&&(identical(other.nif, nif) || other.nif == nif)&&(identical(other.nombreRazon, nombreRazon) || other.nombreRazon == nombreRazon)&&(identical(other.nombreComercial, nombreComercial) || other.nombreComercial == nombreComercial)&&(identical(other.street, street) || other.street == street)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.city, city) || other.city == city)&&(identical(other.province, province) || other.province == province)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.invoiceSeriesPrefix, invoiceSeriesPrefix) || other.invoiceSeriesPrefix == invoiceSeriesPrefix)&&(identical(other.installationNumber, installationNumber) || other.installationNumber == installationNumber)&&(identical(other.softwareId, softwareId) || other.softwareId == softwareId)&&(identical(other.softwareVersion, softwareVersion) || other.softwareVersion == softwareVersion)&&(identical(other.softwareName, softwareName) || other.softwareName == softwareName)&&(identical(other.networkId, networkId) || other.networkId == networkId));
}


@override
int get hashCode => Object.hash(runtimeType,nif,nombreRazon,nombreComercial,street,postalCode,city,province,countryCode,invoiceSeriesPrefix,installationNumber,softwareId,softwareVersion,softwareName,networkId);

@override
String toString() {
  return 'BusinessConfig(nif: $nif, nombreRazon: $nombreRazon, nombreComercial: $nombreComercial, street: $street, postalCode: $postalCode, city: $city, province: $province, countryCode: $countryCode, invoiceSeriesPrefix: $invoiceSeriesPrefix, installationNumber: $installationNumber, softwareId: $softwareId, softwareVersion: $softwareVersion, softwareName: $softwareName, networkId: $networkId)';
}


}

/// @nodoc
abstract mixin class $BusinessConfigCopyWith<$Res>  {
  factory $BusinessConfigCopyWith(BusinessConfig value, $Res Function(BusinessConfig) _then) = _$BusinessConfigCopyWithImpl;
@useResult
$Res call({
 SpanishTaxId nif, String nombreRazon, String? nombreComercial, String street, String postalCode, String city, Province province, String countryCode, InvoiceSeries invoiceSeriesPrefix, String installationNumber, String softwareId, String softwareVersion, String softwareName, String? networkId
});




}
/// @nodoc
class _$BusinessConfigCopyWithImpl<$Res>
    implements $BusinessConfigCopyWith<$Res> {
  _$BusinessConfigCopyWithImpl(this._self, this._then);

  final BusinessConfig _self;
  final $Res Function(BusinessConfig) _then;

/// Create a copy of BusinessConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nif = null,Object? nombreRazon = null,Object? nombreComercial = freezed,Object? street = null,Object? postalCode = null,Object? city = null,Object? province = null,Object? countryCode = null,Object? invoiceSeriesPrefix = null,Object? installationNumber = null,Object? softwareId = null,Object? softwareVersion = null,Object? softwareName = null,Object? networkId = freezed,}) {
  return _then(_self.copyWith(
nif: null == nif ? _self.nif : nif // ignore: cast_nullable_to_non_nullable
as SpanishTaxId,nombreRazon: null == nombreRazon ? _self.nombreRazon : nombreRazon // ignore: cast_nullable_to_non_nullable
as String,nombreComercial: freezed == nombreComercial ? _self.nombreComercial : nombreComercial // ignore: cast_nullable_to_non_nullable
as String?,street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,postalCode: null == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,province: null == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as Province,countryCode: null == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String,invoiceSeriesPrefix: null == invoiceSeriesPrefix ? _self.invoiceSeriesPrefix : invoiceSeriesPrefix // ignore: cast_nullable_to_non_nullable
as InvoiceSeries,installationNumber: null == installationNumber ? _self.installationNumber : installationNumber // ignore: cast_nullable_to_non_nullable
as String,softwareId: null == softwareId ? _self.softwareId : softwareId // ignore: cast_nullable_to_non_nullable
as String,softwareVersion: null == softwareVersion ? _self.softwareVersion : softwareVersion // ignore: cast_nullable_to_non_nullable
as String,softwareName: null == softwareName ? _self.softwareName : softwareName // ignore: cast_nullable_to_non_nullable
as String,networkId: freezed == networkId ? _self.networkId : networkId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BusinessConfig].
extension BusinessConfigPatterns on BusinessConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BusinessConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BusinessConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BusinessConfig value)  $default,){
final _that = this;
switch (_that) {
case _BusinessConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BusinessConfig value)?  $default,){
final _that = this;
switch (_that) {
case _BusinessConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SpanishTaxId nif,  String nombreRazon,  String? nombreComercial,  String street,  String postalCode,  String city,  Province province,  String countryCode,  InvoiceSeries invoiceSeriesPrefix,  String installationNumber,  String softwareId,  String softwareVersion,  String softwareName,  String? networkId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BusinessConfig() when $default != null:
return $default(_that.nif,_that.nombreRazon,_that.nombreComercial,_that.street,_that.postalCode,_that.city,_that.province,_that.countryCode,_that.invoiceSeriesPrefix,_that.installationNumber,_that.softwareId,_that.softwareVersion,_that.softwareName,_that.networkId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SpanishTaxId nif,  String nombreRazon,  String? nombreComercial,  String street,  String postalCode,  String city,  Province province,  String countryCode,  InvoiceSeries invoiceSeriesPrefix,  String installationNumber,  String softwareId,  String softwareVersion,  String softwareName,  String? networkId)  $default,) {final _that = this;
switch (_that) {
case _BusinessConfig():
return $default(_that.nif,_that.nombreRazon,_that.nombreComercial,_that.street,_that.postalCode,_that.city,_that.province,_that.countryCode,_that.invoiceSeriesPrefix,_that.installationNumber,_that.softwareId,_that.softwareVersion,_that.softwareName,_that.networkId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SpanishTaxId nif,  String nombreRazon,  String? nombreComercial,  String street,  String postalCode,  String city,  Province province,  String countryCode,  InvoiceSeries invoiceSeriesPrefix,  String installationNumber,  String softwareId,  String softwareVersion,  String softwareName,  String? networkId)?  $default,) {final _that = this;
switch (_that) {
case _BusinessConfig() when $default != null:
return $default(_that.nif,_that.nombreRazon,_that.nombreComercial,_that.street,_that.postalCode,_that.city,_that.province,_that.countryCode,_that.invoiceSeriesPrefix,_that.installationNumber,_that.softwareId,_that.softwareVersion,_that.softwareName,_that.networkId);case _:
  return null;

}
}

}

/// @nodoc


class _BusinessConfig extends BusinessConfig {
  const _BusinessConfig({required this.nif, required this.nombreRazon, this.nombreComercial, required this.street, required this.postalCode, required this.city, required this.province, this.countryCode = 'ES', required this.invoiceSeriesPrefix, required this.installationNumber, required this.softwareId, required this.softwareVersion, this.softwareName = 'Mollar TPV', this.networkId}): super._();
  

/// NIF/CIF del negocio emisor.
@override final  SpanishTaxId nif;
/// Nombre o razón social del negocio.
@override final  String nombreRazon;
/// Nombre comercial (opcional, para mostrar en facturas).
@override final  String? nombreComercial;
/// Dirección fiscal: calle y número.
@override final  String street;
/// Código postal.
@override final  String postalCode;
/// Municipio.
@override final  String city;
/// Provincia (código INE de 2 dígitos).
@override final  Province province;
/// Código de país ISO 3166-1 alpha-2.
@override@JsonKey() final  String countryCode;
/// Serie para numeración de facturas (e.g., "A", "AF2").
@override final  InvoiceSeries invoiceSeriesPrefix;
/// Número de instalación del sistema de facturación.
@override final  String installationNumber;
/// Identificador del software de facturación.
@override final  String softwareId;
/// Versión del software de facturación.
@override final  String softwareVersion;
/// Nombre del software de facturación.
@override@JsonKey() final  String softwareName;
/// Identificador de red (opcional, para sistemas conectados).
@override final  String? networkId;

/// Create a copy of BusinessConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BusinessConfigCopyWith<_BusinessConfig> get copyWith => __$BusinessConfigCopyWithImpl<_BusinessConfig>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BusinessConfig&&(identical(other.nif, nif) || other.nif == nif)&&(identical(other.nombreRazon, nombreRazon) || other.nombreRazon == nombreRazon)&&(identical(other.nombreComercial, nombreComercial) || other.nombreComercial == nombreComercial)&&(identical(other.street, street) || other.street == street)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.city, city) || other.city == city)&&(identical(other.province, province) || other.province == province)&&(identical(other.countryCode, countryCode) || other.countryCode == countryCode)&&(identical(other.invoiceSeriesPrefix, invoiceSeriesPrefix) || other.invoiceSeriesPrefix == invoiceSeriesPrefix)&&(identical(other.installationNumber, installationNumber) || other.installationNumber == installationNumber)&&(identical(other.softwareId, softwareId) || other.softwareId == softwareId)&&(identical(other.softwareVersion, softwareVersion) || other.softwareVersion == softwareVersion)&&(identical(other.softwareName, softwareName) || other.softwareName == softwareName)&&(identical(other.networkId, networkId) || other.networkId == networkId));
}


@override
int get hashCode => Object.hash(runtimeType,nif,nombreRazon,nombreComercial,street,postalCode,city,province,countryCode,invoiceSeriesPrefix,installationNumber,softwareId,softwareVersion,softwareName,networkId);

@override
String toString() {
  return 'BusinessConfig(nif: $nif, nombreRazon: $nombreRazon, nombreComercial: $nombreComercial, street: $street, postalCode: $postalCode, city: $city, province: $province, countryCode: $countryCode, invoiceSeriesPrefix: $invoiceSeriesPrefix, installationNumber: $installationNumber, softwareId: $softwareId, softwareVersion: $softwareVersion, softwareName: $softwareName, networkId: $networkId)';
}


}

/// @nodoc
abstract mixin class _$BusinessConfigCopyWith<$Res> implements $BusinessConfigCopyWith<$Res> {
  factory _$BusinessConfigCopyWith(_BusinessConfig value, $Res Function(_BusinessConfig) _then) = __$BusinessConfigCopyWithImpl;
@override @useResult
$Res call({
 SpanishTaxId nif, String nombreRazon, String? nombreComercial, String street, String postalCode, String city, Province province, String countryCode, InvoiceSeries invoiceSeriesPrefix, String installationNumber, String softwareId, String softwareVersion, String softwareName, String? networkId
});




}
/// @nodoc
class __$BusinessConfigCopyWithImpl<$Res>
    implements _$BusinessConfigCopyWith<$Res> {
  __$BusinessConfigCopyWithImpl(this._self, this._then);

  final _BusinessConfig _self;
  final $Res Function(_BusinessConfig) _then;

/// Create a copy of BusinessConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nif = null,Object? nombreRazon = null,Object? nombreComercial = freezed,Object? street = null,Object? postalCode = null,Object? city = null,Object? province = null,Object? countryCode = null,Object? invoiceSeriesPrefix = null,Object? installationNumber = null,Object? softwareId = null,Object? softwareVersion = null,Object? softwareName = null,Object? networkId = freezed,}) {
  return _then(_BusinessConfig(
nif: null == nif ? _self.nif : nif // ignore: cast_nullable_to_non_nullable
as SpanishTaxId,nombreRazon: null == nombreRazon ? _self.nombreRazon : nombreRazon // ignore: cast_nullable_to_non_nullable
as String,nombreComercial: freezed == nombreComercial ? _self.nombreComercial : nombreComercial // ignore: cast_nullable_to_non_nullable
as String?,street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,postalCode: null == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,province: null == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as Province,countryCode: null == countryCode ? _self.countryCode : countryCode // ignore: cast_nullable_to_non_nullable
as String,invoiceSeriesPrefix: null == invoiceSeriesPrefix ? _self.invoiceSeriesPrefix : invoiceSeriesPrefix // ignore: cast_nullable_to_non_nullable
as InvoiceSeries,installationNumber: null == installationNumber ? _self.installationNumber : installationNumber // ignore: cast_nullable_to_non_nullable
as String,softwareId: null == softwareId ? _self.softwareId : softwareId // ignore: cast_nullable_to_non_nullable
as String,softwareVersion: null == softwareVersion ? _self.softwareVersion : softwareVersion // ignore: cast_nullable_to_non_nullable
as String,softwareName: null == softwareName ? _self.softwareName : softwareName // ignore: cast_nullable_to_non_nullable
as String,networkId: freezed == networkId ? _self.networkId : networkId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
