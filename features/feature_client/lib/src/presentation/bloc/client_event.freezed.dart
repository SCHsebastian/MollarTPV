// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClientEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ClientEvent()';
}


}

/// @nodoc
class $ClientEventCopyWith<$Res>  {
$ClientEventCopyWith(ClientEvent _, $Res Function(ClientEvent) __);
}


/// Adds pattern-matching-related methods to [ClientEvent].
extension ClientEventPatterns on ClientEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ClientsLoadRequested value)?  loadRequested,TResult Function( ClientsSearchRequested value)?  searchRequested,TResult Function( ClientCreateRequested value)?  createRequested,TResult Function( ClientUpdateRequested value)?  updateRequested,TResult Function( ClientDeleteRequested value)?  deleteRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ClientsLoadRequested() when loadRequested != null:
return loadRequested(_that);case ClientsSearchRequested() when searchRequested != null:
return searchRequested(_that);case ClientCreateRequested() when createRequested != null:
return createRequested(_that);case ClientUpdateRequested() when updateRequested != null:
return updateRequested(_that);case ClientDeleteRequested() when deleteRequested != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ClientsLoadRequested value)  loadRequested,required TResult Function( ClientsSearchRequested value)  searchRequested,required TResult Function( ClientCreateRequested value)  createRequested,required TResult Function( ClientUpdateRequested value)  updateRequested,required TResult Function( ClientDeleteRequested value)  deleteRequested,}){
final _that = this;
switch (_that) {
case ClientsLoadRequested():
return loadRequested(_that);case ClientsSearchRequested():
return searchRequested(_that);case ClientCreateRequested():
return createRequested(_that);case ClientUpdateRequested():
return updateRequested(_that);case ClientDeleteRequested():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ClientsLoadRequested value)?  loadRequested,TResult? Function( ClientsSearchRequested value)?  searchRequested,TResult? Function( ClientCreateRequested value)?  createRequested,TResult? Function( ClientUpdateRequested value)?  updateRequested,TResult? Function( ClientDeleteRequested value)?  deleteRequested,}){
final _that = this;
switch (_that) {
case ClientsLoadRequested() when loadRequested != null:
return loadRequested(_that);case ClientsSearchRequested() when searchRequested != null:
return searchRequested(_that);case ClientCreateRequested() when createRequested != null:
return createRequested(_that);case ClientUpdateRequested() when updateRequested != null:
return updateRequested(_that);case ClientDeleteRequested() when deleteRequested != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loadRequested,TResult Function( String query)?  searchRequested,TResult Function( String nif,  String name,  String? email,  String? phone,  String? street,  String? postalCode,  String? city,  Province? province)?  createRequested,TResult Function( String id,  String nif,  String name,  String? email,  String? phone,  String? street,  String? postalCode,  String? city,  Province? province)?  updateRequested,TResult Function( String id)?  deleteRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ClientsLoadRequested() when loadRequested != null:
return loadRequested();case ClientsSearchRequested() when searchRequested != null:
return searchRequested(_that.query);case ClientCreateRequested() when createRequested != null:
return createRequested(_that.nif,_that.name,_that.email,_that.phone,_that.street,_that.postalCode,_that.city,_that.province);case ClientUpdateRequested() when updateRequested != null:
return updateRequested(_that.id,_that.nif,_that.name,_that.email,_that.phone,_that.street,_that.postalCode,_that.city,_that.province);case ClientDeleteRequested() when deleteRequested != null:
return deleteRequested(_that.id);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loadRequested,required TResult Function( String query)  searchRequested,required TResult Function( String nif,  String name,  String? email,  String? phone,  String? street,  String? postalCode,  String? city,  Province? province)  createRequested,required TResult Function( String id,  String nif,  String name,  String? email,  String? phone,  String? street,  String? postalCode,  String? city,  Province? province)  updateRequested,required TResult Function( String id)  deleteRequested,}) {final _that = this;
switch (_that) {
case ClientsLoadRequested():
return loadRequested();case ClientsSearchRequested():
return searchRequested(_that.query);case ClientCreateRequested():
return createRequested(_that.nif,_that.name,_that.email,_that.phone,_that.street,_that.postalCode,_that.city,_that.province);case ClientUpdateRequested():
return updateRequested(_that.id,_that.nif,_that.name,_that.email,_that.phone,_that.street,_that.postalCode,_that.city,_that.province);case ClientDeleteRequested():
return deleteRequested(_that.id);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loadRequested,TResult? Function( String query)?  searchRequested,TResult? Function( String nif,  String name,  String? email,  String? phone,  String? street,  String? postalCode,  String? city,  Province? province)?  createRequested,TResult? Function( String id,  String nif,  String name,  String? email,  String? phone,  String? street,  String? postalCode,  String? city,  Province? province)?  updateRequested,TResult? Function( String id)?  deleteRequested,}) {final _that = this;
switch (_that) {
case ClientsLoadRequested() when loadRequested != null:
return loadRequested();case ClientsSearchRequested() when searchRequested != null:
return searchRequested(_that.query);case ClientCreateRequested() when createRequested != null:
return createRequested(_that.nif,_that.name,_that.email,_that.phone,_that.street,_that.postalCode,_that.city,_that.province);case ClientUpdateRequested() when updateRequested != null:
return updateRequested(_that.id,_that.nif,_that.name,_that.email,_that.phone,_that.street,_that.postalCode,_that.city,_that.province);case ClientDeleteRequested() when deleteRequested != null:
return deleteRequested(_that.id);case _:
  return null;

}
}

}

/// @nodoc


class ClientsLoadRequested implements ClientEvent {
  const ClientsLoadRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientsLoadRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ClientEvent.loadRequested()';
}


}




/// @nodoc


class ClientsSearchRequested implements ClientEvent {
  const ClientsSearchRequested({required this.query});
  

 final  String query;

/// Create a copy of ClientEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientsSearchRequestedCopyWith<ClientsSearchRequested> get copyWith => _$ClientsSearchRequestedCopyWithImpl<ClientsSearchRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientsSearchRequested&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode => Object.hash(runtimeType,query);

@override
String toString() {
  return 'ClientEvent.searchRequested(query: $query)';
}


}

/// @nodoc
abstract mixin class $ClientsSearchRequestedCopyWith<$Res> implements $ClientEventCopyWith<$Res> {
  factory $ClientsSearchRequestedCopyWith(ClientsSearchRequested value, $Res Function(ClientsSearchRequested) _then) = _$ClientsSearchRequestedCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class _$ClientsSearchRequestedCopyWithImpl<$Res>
    implements $ClientsSearchRequestedCopyWith<$Res> {
  _$ClientsSearchRequestedCopyWithImpl(this._self, this._then);

  final ClientsSearchRequested _self;
  final $Res Function(ClientsSearchRequested) _then;

/// Create a copy of ClientEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(ClientsSearchRequested(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class ClientCreateRequested implements ClientEvent {
  const ClientCreateRequested({required this.nif, required this.name, this.email, this.phone, this.street, this.postalCode, this.city, this.province});
  

 final  String nif;
 final  String name;
 final  String? email;
 final  String? phone;
 final  String? street;
 final  String? postalCode;
 final  String? city;
 final  Province? province;

/// Create a copy of ClientEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientCreateRequestedCopyWith<ClientCreateRequested> get copyWith => _$ClientCreateRequestedCopyWithImpl<ClientCreateRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientCreateRequested&&(identical(other.nif, nif) || other.nif == nif)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.street, street) || other.street == street)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.city, city) || other.city == city)&&(identical(other.province, province) || other.province == province));
}


@override
int get hashCode => Object.hash(runtimeType,nif,name,email,phone,street,postalCode,city,province);

@override
String toString() {
  return 'ClientEvent.createRequested(nif: $nif, name: $name, email: $email, phone: $phone, street: $street, postalCode: $postalCode, city: $city, province: $province)';
}


}

/// @nodoc
abstract mixin class $ClientCreateRequestedCopyWith<$Res> implements $ClientEventCopyWith<$Res> {
  factory $ClientCreateRequestedCopyWith(ClientCreateRequested value, $Res Function(ClientCreateRequested) _then) = _$ClientCreateRequestedCopyWithImpl;
@useResult
$Res call({
 String nif, String name, String? email, String? phone, String? street, String? postalCode, String? city, Province? province
});




}
/// @nodoc
class _$ClientCreateRequestedCopyWithImpl<$Res>
    implements $ClientCreateRequestedCopyWith<$Res> {
  _$ClientCreateRequestedCopyWithImpl(this._self, this._then);

  final ClientCreateRequested _self;
  final $Res Function(ClientCreateRequested) _then;

/// Create a copy of ClientEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? nif = null,Object? name = null,Object? email = freezed,Object? phone = freezed,Object? street = freezed,Object? postalCode = freezed,Object? city = freezed,Object? province = freezed,}) {
  return _then(ClientCreateRequested(
nif: null == nif ? _self.nif : nif // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,street: freezed == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,province: freezed == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as Province?,
  ));
}


}

/// @nodoc


class ClientUpdateRequested implements ClientEvent {
  const ClientUpdateRequested({required this.id, required this.nif, required this.name, this.email, this.phone, this.street, this.postalCode, this.city, this.province});
  

 final  String id;
 final  String nif;
 final  String name;
 final  String? email;
 final  String? phone;
 final  String? street;
 final  String? postalCode;
 final  String? city;
 final  Province? province;

/// Create a copy of ClientEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientUpdateRequestedCopyWith<ClientUpdateRequested> get copyWith => _$ClientUpdateRequestedCopyWithImpl<ClientUpdateRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientUpdateRequested&&(identical(other.id, id) || other.id == id)&&(identical(other.nif, nif) || other.nif == nif)&&(identical(other.name, name) || other.name == name)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.street, street) || other.street == street)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.city, city) || other.city == city)&&(identical(other.province, province) || other.province == province));
}


@override
int get hashCode => Object.hash(runtimeType,id,nif,name,email,phone,street,postalCode,city,province);

@override
String toString() {
  return 'ClientEvent.updateRequested(id: $id, nif: $nif, name: $name, email: $email, phone: $phone, street: $street, postalCode: $postalCode, city: $city, province: $province)';
}


}

/// @nodoc
abstract mixin class $ClientUpdateRequestedCopyWith<$Res> implements $ClientEventCopyWith<$Res> {
  factory $ClientUpdateRequestedCopyWith(ClientUpdateRequested value, $Res Function(ClientUpdateRequested) _then) = _$ClientUpdateRequestedCopyWithImpl;
@useResult
$Res call({
 String id, String nif, String name, String? email, String? phone, String? street, String? postalCode, String? city, Province? province
});




}
/// @nodoc
class _$ClientUpdateRequestedCopyWithImpl<$Res>
    implements $ClientUpdateRequestedCopyWith<$Res> {
  _$ClientUpdateRequestedCopyWithImpl(this._self, this._then);

  final ClientUpdateRequested _self;
  final $Res Function(ClientUpdateRequested) _then;

/// Create a copy of ClientEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nif = null,Object? name = null,Object? email = freezed,Object? phone = freezed,Object? street = freezed,Object? postalCode = freezed,Object? city = freezed,Object? province = freezed,}) {
  return _then(ClientUpdateRequested(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,nif: null == nif ? _self.nif : nif // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,email: freezed == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String?,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,street: freezed == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String?,postalCode: freezed == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,province: freezed == province ? _self.province : province // ignore: cast_nullable_to_non_nullable
as Province?,
  ));
}


}

/// @nodoc


class ClientDeleteRequested implements ClientEvent {
  const ClientDeleteRequested({required this.id});
  

 final  String id;

/// Create a copy of ClientEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientDeleteRequestedCopyWith<ClientDeleteRequested> get copyWith => _$ClientDeleteRequestedCopyWithImpl<ClientDeleteRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientDeleteRequested&&(identical(other.id, id) || other.id == id));
}


@override
int get hashCode => Object.hash(runtimeType,id);

@override
String toString() {
  return 'ClientEvent.deleteRequested(id: $id)';
}


}

/// @nodoc
abstract mixin class $ClientDeleteRequestedCopyWith<$Res> implements $ClientEventCopyWith<$Res> {
  factory $ClientDeleteRequestedCopyWith(ClientDeleteRequested value, $Res Function(ClientDeleteRequested) _then) = _$ClientDeleteRequestedCopyWithImpl;
@useResult
$Res call({
 String id
});




}
/// @nodoc
class _$ClientDeleteRequestedCopyWithImpl<$Res>
    implements $ClientDeleteRequestedCopyWith<$Res> {
  _$ClientDeleteRequestedCopyWithImpl(this._self, this._then);

  final ClientDeleteRequested _self;
  final $Res Function(ClientDeleteRequested) _then;

/// Create a copy of ClientEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,}) {
  return _then(ClientDeleteRequested(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
