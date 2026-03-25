// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'business_settings_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BusinessSettingsEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessSettingsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BusinessSettingsEvent()';
}


}

/// @nodoc
class $BusinessSettingsEventCopyWith<$Res>  {
$BusinessSettingsEventCopyWith(BusinessSettingsEvent _, $Res Function(BusinessSettingsEvent) __);
}


/// Adds pattern-matching-related methods to [BusinessSettingsEvent].
extension BusinessSettingsEventPatterns on BusinessSettingsEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BusinessSettingsLoadRequested value)?  loadRequested,TResult Function( BusinessSettingsSaveRequested value)?  saveRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BusinessSettingsLoadRequested() when loadRequested != null:
return loadRequested(_that);case BusinessSettingsSaveRequested() when saveRequested != null:
return saveRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BusinessSettingsLoadRequested value)  loadRequested,required TResult Function( BusinessSettingsSaveRequested value)  saveRequested,}){
final _that = this;
switch (_that) {
case BusinessSettingsLoadRequested():
return loadRequested(_that);case BusinessSettingsSaveRequested():
return saveRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BusinessSettingsLoadRequested value)?  loadRequested,TResult? Function( BusinessSettingsSaveRequested value)?  saveRequested,}){
final _that = this;
switch (_that) {
case BusinessSettingsLoadRequested() when loadRequested != null:
return loadRequested(_that);case BusinessSettingsSaveRequested() when saveRequested != null:
return saveRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loadRequested,TResult Function( String nif,  String nombreRazon,  String? nombreComercial,  String street,  String postalCode,  String city,  Province province,  String invoiceSeriesPrefix,  String installationNumber)?  saveRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BusinessSettingsLoadRequested() when loadRequested != null:
return loadRequested();case BusinessSettingsSaveRequested() when saveRequested != null:
return saveRequested(_that.nif,_that.nombreRazon,_that.nombreComercial,_that.street,_that.postalCode,_that.city,_that.province,_that.invoiceSeriesPrefix,_that.installationNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loadRequested,required TResult Function( String nif,  String nombreRazon,  String? nombreComercial,  String street,  String postalCode,  String city,  Province province,  String invoiceSeriesPrefix,  String installationNumber)  saveRequested,}) {final _that = this;
switch (_that) {
case BusinessSettingsLoadRequested():
return loadRequested();case BusinessSettingsSaveRequested():
return saveRequested(_that.nif,_that.nombreRazon,_that.nombreComercial,_that.street,_that.postalCode,_that.city,_that.province,_that.invoiceSeriesPrefix,_that.installationNumber);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loadRequested,TResult? Function( String nif,  String nombreRazon,  String? nombreComercial,  String street,  String postalCode,  String city,  Province province,  String invoiceSeriesPrefix,  String installationNumber)?  saveRequested,}) {final _that = this;
switch (_that) {
case BusinessSettingsLoadRequested() when loadRequested != null:
return loadRequested();case BusinessSettingsSaveRequested() when saveRequested != null:
return saveRequested(_that.nif,_that.nombreRazon,_that.nombreComercial,_that.street,_that.postalCode,_that.city,_that.province,_that.invoiceSeriesPrefix,_that.installationNumber);case _:
  return null;

}
}

}

/// @nodoc


class BusinessSettingsLoadRequested implements BusinessSettingsEvent {
  const BusinessSettingsLoadRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessSettingsLoadRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BusinessSettingsEvent.loadRequested()';
}


}




/// @nodoc


class BusinessSettingsSaveRequested implements BusinessSettingsEvent {
  const BusinessSettingsSaveRequested({required this.nif, required this.nombreRazon, this.nombreComercial, required this.street, required this.postalCode, required this.city, required this.province, required this.invoiceSeriesPrefix, required this.installationNumber});
  

 final  String nif;
 final  String nombreRazon;
 final  String? nombreComercial;
 final  String street;
 final  String postalCode;
 final  String city;
 final  Province province;
 final  String invoiceSeriesPrefix;
 final  String installationNumber;

/// Create a copy of BusinessSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessSettingsSaveRequestedCopyWith<BusinessSettingsSaveRequested> get copyWith => _$BusinessSettingsSaveRequestedCopyWithImpl<BusinessSettingsSaveRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessSettingsSaveRequested&&(identical(other.nif, nif) || other.nif == nif)&&(identical(other.nombreRazon, nombreRazon) || other.nombreRazon == nombreRazon)&&(identical(other.nombreComercial, nombreComercial) || other.nombreComercial == nombreComercial)&&(identical(other.street, street) || other.street == street)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.city, city) || other.city == city)&&(identical(other.province, province) || other.province == province)&&(identical(other.invoiceSeriesPrefix, invoiceSeriesPrefix) || other.invoiceSeriesPrefix == invoiceSeriesPrefix)&&(identical(other.installationNumber, installationNumber) || other.installationNumber == installationNumber));
}


@override
int get hashCode => Object.hash(runtimeType,nif,nombreRazon,nombreComercial,street,postalCode,city,province,invoiceSeriesPrefix,installationNumber);

@override
String toString() {
  return 'BusinessSettingsEvent.saveRequested(nif: $nif, nombreRazon: $nombreRazon, nombreComercial: $nombreComercial, street: $street, postalCode: $postalCode, city: $city, province: $province, invoiceSeriesPrefix: $invoiceSeriesPrefix, installationNumber: $installationNumber)';
}


}

/// @nodoc
abstract mixin class $BusinessSettingsSaveRequestedCopyWith<$Res> implements $BusinessSettingsEventCopyWith<$Res> {
  factory $BusinessSettingsSaveRequestedCopyWith(BusinessSettingsSaveRequested value, $Res Function(BusinessSettingsSaveRequested) _then) = _$BusinessSettingsSaveRequestedCopyWithImpl;
@useResult
$Res call({
 String nif, String nombreRazon, String? nombreComercial, String street, String postalCode, String city, Province province, String invoiceSeriesPrefix, String installationNumber
});




}
/// @nodoc
class _$BusinessSettingsSaveRequestedCopyWithImpl<$Res>
    implements $BusinessSettingsSaveRequestedCopyWith<$Res> {
  _$BusinessSettingsSaveRequestedCopyWithImpl(this._self, this._then);

  final BusinessSettingsSaveRequested _self;
  final $Res Function(BusinessSettingsSaveRequested) _then;

/// Create a copy of BusinessSettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? nif = null,Object? nombreRazon = null,Object? nombreComercial = freezed,Object? street = null,Object? postalCode = null,Object? city = null,Object? province = null,Object? invoiceSeriesPrefix = null,Object? installationNumber = null,}) {
  return _then(BusinessSettingsSaveRequested(
nif: null == nif ? _self.nif : nif // ignore: cast_nullable_to_non_nullable
as String,nombreRazon: null == nombreRazon ? _self.nombreRazon : nombreRazon // ignore: cast_nullable_to_non_nullable
as String,nombreComercial: freezed == nombreComercial ? _self.nombreComercial : nombreComercial // ignore: cast_nullable_to_non_nullable
as String?,street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,postalCode: null == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,province: null == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as Province,invoiceSeriesPrefix: null == invoiceSeriesPrefix ? _self.invoiceSeriesPrefix : invoiceSeriesPrefix // ignore: cast_nullable_to_non_nullable
as String,installationNumber: null == installationNumber ? _self.installationNumber : installationNumber // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
