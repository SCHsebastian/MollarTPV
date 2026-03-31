// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Client {

 String get id; SpanishTaxId get nif;/// Nombre del cliente.
 ClientName get name;/// Correo electrónico del cliente.
 Email? get email;/// Teléfono del cliente.
 PhoneNumber? get phone; String? get street; String? get postalCode; String? get city; Province? get province;
/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientCopyWith<Client> get copyWith => _$ClientCopyWithImpl<Client>(this as Client, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Client&&(identical(other.id, id) || other.id == id)&&(identical(other.nif, nif) || other.nif == nif)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.street, street) || other.street == street)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.city, city) || other.city == city)&&(identical(other.province, province) || other.province == province));
}


@override
int get hashCode => Object.hash(runtimeType,id,nif,name,email,phone,street,postalCode,city,province);

@override
String toString() {
  return 'Client(id: $id, nif: $nif, name: $name, email: $email, phone: $phone, street: $street, postalCode: $postalCode, city: $city, province: $province)';
}


}

/// @nodoc
abstract mixin class $ClientCopyWith<$Res>  {
  factory $ClientCopyWith(Client value, $Res Function(Client) _then) = _$ClientCopyWithImpl;
@useResult
$Res call({
 String id, SpanishTaxId nif, ClientName name, Email? email, PhoneNumber? phone, String? street, String? postalCode, String? city, Province? province
});


$ClientNameCopyWith<$Res> get name;$EmailCopyWith<$Res>? get email;$PhoneNumberCopyWith<$Res>? get phone;

}
/// @nodoc
class _$ClientCopyWithImpl<$Res>
    implements $ClientCopyWith<$Res> {
  _$ClientCopyWithImpl(this._self, this._then);

  final Client _self;
  final $Res Function(Client) _then;

/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nif = null,Object? name = null,Object? email = freezed,Object? phone = freezed,Object? street = freezed,Object? postalCode = freezed,Object? city = freezed,Object? province = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nif: null == nif ? _self.nif : nif // ignore: cast_nullable_to_non_nullable
as SpanishTaxId,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as ClientName,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as Email?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber?,street: freezed == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,province: freezed == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as Province?,
  ));
}
/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientNameCopyWith<$Res> get name {
  
  return $ClientNameCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EmailCopyWith<$Res>? get email {
    if (_self.email == null) {
    return null;
  }

  return $EmailCopyWith<$Res>(_self.email!, (value) {
    return _then(_self.copyWith(email: value));
  });
}/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhoneNumberCopyWith<$Res>? get phone {
    if (_self.phone == null) {
    return null;
  }

  return $PhoneNumberCopyWith<$Res>(_self.phone!, (value) {
    return _then(_self.copyWith(phone: value));
  });
}
}


/// Adds pattern-matching-related methods to [Client].
extension ClientPatterns on Client {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Client value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Client() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Client value)  $default,){
final _that = this;
switch (_that) {
case _Client():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Client value)?  $default,){
final _that = this;
switch (_that) {
case _Client() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  SpanishTaxId nif,  ClientName name,  Email? email,  PhoneNumber? phone,  String? street,  String? postalCode,  String? city,  Province? province)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Client() when $default != null:
return $default(_that.id,_that.nif,_that.name,_that.email,_that.phone,_that.street,_that.postalCode,_that.city,_that.province);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  SpanishTaxId nif,  ClientName name,  Email? email,  PhoneNumber? phone,  String? street,  String? postalCode,  String? city,  Province? province)  $default,) {final _that = this;
switch (_that) {
case _Client():
return $default(_that.id,_that.nif,_that.name,_that.email,_that.phone,_that.street,_that.postalCode,_that.city,_that.province);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  SpanishTaxId nif,  ClientName name,  Email? email,  PhoneNumber? phone,  String? street,  String? postalCode,  String? city,  Province? province)?  $default,) {final _that = this;
switch (_that) {
case _Client() when $default != null:
return $default(_that.id,_that.nif,_that.name,_that.email,_that.phone,_that.street,_that.postalCode,_that.city,_that.province);case _:
  return null;

}
}

}

/// @nodoc


class _Client extends Client {
  const _Client({required this.id, required this.nif, required this.name, this.email, this.phone, this.street, this.postalCode, this.city, this.province}): super._();
  

@override final  String id;
@override final  SpanishTaxId nif;
/// Nombre del cliente.
@override final  ClientName name;
/// Correo electrónico del cliente.
@override final  Email? email;
/// Teléfono del cliente.
@override final  PhoneNumber? phone;
@override final  String? street;
@override final  String? postalCode;
@override final  String? city;
@override final  Province? province;

/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ClientCopyWith<_Client> get copyWith => __$ClientCopyWithImpl<_Client>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Client&&(identical(other.id, id) || other.id == id)&&(identical(other.nif, nif) || other.nif == nif)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.street, street) || other.street == street)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.city, city) || other.city == city)&&(identical(other.province, province) || other.province == province));
}


@override
int get hashCode => Object.hash(runtimeType,id,nif,name,email,phone,street,postalCode,city,province);

@override
String toString() {
  return 'Client(id: $id, nif: $nif, name: $name, email: $email, phone: $phone, street: $street, postalCode: $postalCode, city: $city, province: $province)';
}


}

/// @nodoc
abstract mixin class _$ClientCopyWith<$Res> implements $ClientCopyWith<$Res> {
  factory _$ClientCopyWith(_Client value, $Res Function(_Client) _then) = __$ClientCopyWithImpl;
@override @useResult
$Res call({
 String id, SpanishTaxId nif, ClientName name, Email? email, PhoneNumber? phone, String? street, String? postalCode, String? city, Province? province
});


@override $ClientNameCopyWith<$Res> get name;@override $EmailCopyWith<$Res>? get email;@override $PhoneNumberCopyWith<$Res>? get phone;

}
/// @nodoc
class __$ClientCopyWithImpl<$Res>
    implements _$ClientCopyWith<$Res> {
  __$ClientCopyWithImpl(this._self, this._then);

  final _Client _self;
  final $Res Function(_Client) _then;

/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nif = null,Object? name = null,Object? email = freezed,Object? phone = freezed,Object? street = freezed,Object? postalCode = freezed,Object? city = freezed,Object? province = freezed,}) {
  return _then(_Client(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nif: null == nif ? _self.nif : nif // ignore: cast_nullable_to_non_nullable
as SpanishTaxId,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as ClientName,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as Email?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as PhoneNumber?,street: freezed == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,province: freezed == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as Province?,
  ));
}

/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ClientNameCopyWith<$Res> get name {
  
  return $ClientNameCopyWith<$Res>(_self.name, (value) {
    return _then(_self.copyWith(name: value));
  });
}/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EmailCopyWith<$Res>? get email {
    if (_self.email == null) {
    return null;
  }

  return $EmailCopyWith<$Res>(_self.email!, (value) {
    return _then(_self.copyWith(email: value));
  });
}/// Create a copy of Client
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhoneNumberCopyWith<$Res>? get phone {
    if (_self.phone == null) {
    return null;
  }

  return $PhoneNumberCopyWith<$Res>(_self.phone!, (value) {
    return _then(_self.copyWith(phone: value));
  });
}
}

// dart format on
