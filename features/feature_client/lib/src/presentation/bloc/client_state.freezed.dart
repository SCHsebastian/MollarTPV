// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'client_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ClientState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ClientState()';
}


}

/// @nodoc
class $ClientStateCopyWith<$Res>  {
$ClientStateCopyWith(ClientState _, $Res Function(ClientState) __);
}


/// Adds pattern-matching-related methods to [ClientState].
extension ClientStatePatterns on ClientState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ClientInitial value)?  initial,TResult Function( ClientLoading value)?  loading,TResult Function( ClientSuccess value)?  success,TResult Function( ClientError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ClientInitial() when initial != null:
return initial(_that);case ClientLoading() when loading != null:
return loading(_that);case ClientSuccess() when success != null:
return success(_that);case ClientError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ClientInitial value)  initial,required TResult Function( ClientLoading value)  loading,required TResult Function( ClientSuccess value)  success,required TResult Function( ClientError value)  error,}){
final _that = this;
switch (_that) {
case ClientInitial():
return initial(_that);case ClientLoading():
return loading(_that);case ClientSuccess():
return success(_that);case ClientError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ClientInitial value)?  initial,TResult? Function( ClientLoading value)?  loading,TResult? Function( ClientSuccess value)?  success,TResult? Function( ClientError value)?  error,}){
final _that = this;
switch (_that) {
case ClientInitial() when initial != null:
return initial(_that);case ClientLoading() when loading != null:
return loading(_that);case ClientSuccess() when success != null:
return success(_that);case ClientError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<Client> clients)?  success,TResult Function( Failure failure)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ClientInitial() when initial != null:
return initial();case ClientLoading() when loading != null:
return loading();case ClientSuccess() when success != null:
return success(_that.clients);case ClientError() when error != null:
return error(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<Client> clients)  success,required TResult Function( Failure failure)  error,}) {final _that = this;
switch (_that) {
case ClientInitial():
return initial();case ClientLoading():
return loading();case ClientSuccess():
return success(_that.clients);case ClientError():
return error(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<Client> clients)?  success,TResult? Function( Failure failure)?  error,}) {final _that = this;
switch (_that) {
case ClientInitial() when initial != null:
return initial();case ClientLoading() when loading != null:
return loading();case ClientSuccess() when success != null:
return success(_that.clients);case ClientError() when error != null:
return error(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class ClientInitial implements ClientState {
  const ClientInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ClientState.initial()';
}


}




/// @nodoc


class ClientLoading implements ClientState {
  const ClientLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'ClientState.loading()';
}


}




/// @nodoc


class ClientSuccess implements ClientState {
  const ClientSuccess({required final  List<Client> clients}): _clients = clients;
  

 final  List<Client> _clients;
 List<Client> get clients {
  if (_clients is EqualUnmodifiableListView) return _clients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_clients);
}


/// Create a copy of ClientState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientSuccessCopyWith<ClientSuccess> get copyWith => _$ClientSuccessCopyWithImpl<ClientSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientSuccess&&const DeepCollectionEquality().equals(other._clients, _clients));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_clients));

@override
String toString() {
  return 'ClientState.success(clients: $clients)';
}


}

/// @nodoc
abstract mixin class $ClientSuccessCopyWith<$Res> implements $ClientStateCopyWith<$Res> {
  factory $ClientSuccessCopyWith(ClientSuccess value, $Res Function(ClientSuccess) _then) = _$ClientSuccessCopyWithImpl;
@useResult
$Res call({
 List<Client> clients
});




}
/// @nodoc
class _$ClientSuccessCopyWithImpl<$Res>
    implements $ClientSuccessCopyWith<$Res> {
  _$ClientSuccessCopyWithImpl(this._self, this._then);

  final ClientSuccess _self;
  final $Res Function(ClientSuccess) _then;

/// Create a copy of ClientState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? clients = null,}) {
  return _then(ClientSuccess(
clients: null == clients ? _self._clients : clients // ignore: cast_nullable_to_non_nullable
as List<Client>,
  ));
}


}

/// @nodoc


class ClientError implements ClientState {
  const ClientError({required this.failure});
  

 final  Failure failure;

/// Create a copy of ClientState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ClientErrorCopyWith<ClientError> get copyWith => _$ClientErrorCopyWithImpl<ClientError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClientError&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'ClientState.error(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ClientErrorCopyWith<$Res> implements $ClientStateCopyWith<$Res> {
  factory $ClientErrorCopyWith(ClientError value, $Res Function(ClientError) _then) = _$ClientErrorCopyWithImpl;
@useResult
$Res call({
 Failure failure
});




}
/// @nodoc
class _$ClientErrorCopyWithImpl<$Res>
    implements $ClientErrorCopyWith<$Res> {
  _$ClientErrorCopyWithImpl(this._self, this._then);

  final ClientError _self;
  final $Res Function(ClientError) _then;

/// Create a copy of ClientState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(ClientError(
failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}


}

// dart format on
