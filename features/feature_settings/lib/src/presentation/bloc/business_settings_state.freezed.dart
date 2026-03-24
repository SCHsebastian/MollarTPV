// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'business_settings_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BusinessSettingsState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessSettingsState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BusinessSettingsState()';
}


}

/// @nodoc
class $BusinessSettingsStateCopyWith<$Res>  {
$BusinessSettingsStateCopyWith(BusinessSettingsState _, $Res Function(BusinessSettingsState) __);
}


/// Adds pattern-matching-related methods to [BusinessSettingsState].
extension BusinessSettingsStatePatterns on BusinessSettingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BusinessSettingsInitial value)?  initial,TResult Function( BusinessSettingsLoading value)?  loading,TResult Function( BusinessSettingsLoaded value)?  loaded,TResult Function( BusinessSettingsSaved value)?  saved,TResult Function( BusinessSettingsError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BusinessSettingsInitial() when initial != null:
return initial(_that);case BusinessSettingsLoading() when loading != null:
return loading(_that);case BusinessSettingsLoaded() when loaded != null:
return loaded(_that);case BusinessSettingsSaved() when saved != null:
return saved(_that);case BusinessSettingsError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BusinessSettingsInitial value)  initial,required TResult Function( BusinessSettingsLoading value)  loading,required TResult Function( BusinessSettingsLoaded value)  loaded,required TResult Function( BusinessSettingsSaved value)  saved,required TResult Function( BusinessSettingsError value)  error,}){
final _that = this;
switch (_that) {
case BusinessSettingsInitial():
return initial(_that);case BusinessSettingsLoading():
return loading(_that);case BusinessSettingsLoaded():
return loaded(_that);case BusinessSettingsSaved():
return saved(_that);case BusinessSettingsError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BusinessSettingsInitial value)?  initial,TResult? Function( BusinessSettingsLoading value)?  loading,TResult? Function( BusinessSettingsLoaded value)?  loaded,TResult? Function( BusinessSettingsSaved value)?  saved,TResult? Function( BusinessSettingsError value)?  error,}){
final _that = this;
switch (_that) {
case BusinessSettingsInitial() when initial != null:
return initial(_that);case BusinessSettingsLoading() when loading != null:
return loading(_that);case BusinessSettingsLoaded() when loaded != null:
return loaded(_that);case BusinessSettingsSaved() when saved != null:
return saved(_that);case BusinessSettingsError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( BusinessConfig? config)?  loaded,TResult Function( BusinessConfig config)?  saved,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BusinessSettingsInitial() when initial != null:
return initial();case BusinessSettingsLoading() when loading != null:
return loading();case BusinessSettingsLoaded() when loaded != null:
return loaded(_that.config);case BusinessSettingsSaved() when saved != null:
return saved(_that.config);case BusinessSettingsError() when error != null:
return error(_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( BusinessConfig? config)  loaded,required TResult Function( BusinessConfig config)  saved,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case BusinessSettingsInitial():
return initial();case BusinessSettingsLoading():
return loading();case BusinessSettingsLoaded():
return loaded(_that.config);case BusinessSettingsSaved():
return saved(_that.config);case BusinessSettingsError():
return error(_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( BusinessConfig? config)?  loaded,TResult? Function( BusinessConfig config)?  saved,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case BusinessSettingsInitial() when initial != null:
return initial();case BusinessSettingsLoading() when loading != null:
return loading();case BusinessSettingsLoaded() when loaded != null:
return loaded(_that.config);case BusinessSettingsSaved() when saved != null:
return saved(_that.config);case BusinessSettingsError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class BusinessSettingsInitial implements BusinessSettingsState {
  const BusinessSettingsInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessSettingsInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BusinessSettingsState.initial()';
}


}




/// @nodoc


class BusinessSettingsLoading implements BusinessSettingsState {
  const BusinessSettingsLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessSettingsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'BusinessSettingsState.loading()';
}


}




/// @nodoc


class BusinessSettingsLoaded implements BusinessSettingsState {
  const BusinessSettingsLoaded({this.config});
  

 final  BusinessConfig? config;

/// Create a copy of BusinessSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessSettingsLoadedCopyWith<BusinessSettingsLoaded> get copyWith => _$BusinessSettingsLoadedCopyWithImpl<BusinessSettingsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessSettingsLoaded&&(identical(other.config, config) || other.config == config));
}


@override
int get hashCode => Object.hash(runtimeType,config);

@override
String toString() {
  return 'BusinessSettingsState.loaded(config: $config)';
}


}

/// @nodoc
abstract mixin class $BusinessSettingsLoadedCopyWith<$Res> implements $BusinessSettingsStateCopyWith<$Res> {
  factory $BusinessSettingsLoadedCopyWith(BusinessSettingsLoaded value, $Res Function(BusinessSettingsLoaded) _then) = _$BusinessSettingsLoadedCopyWithImpl;
@useResult
$Res call({
 BusinessConfig? config
});


$BusinessConfigCopyWith<$Res>? get config;

}
/// @nodoc
class _$BusinessSettingsLoadedCopyWithImpl<$Res>
    implements $BusinessSettingsLoadedCopyWith<$Res> {
  _$BusinessSettingsLoadedCopyWithImpl(this._self, this._then);

  final BusinessSettingsLoaded _self;
  final $Res Function(BusinessSettingsLoaded) _then;

/// Create a copy of BusinessSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? config = freezed,}) {
  return _then(BusinessSettingsLoaded(
config: freezed == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as BusinessConfig?,
  ));
}

/// Create a copy of BusinessSettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BusinessConfigCopyWith<$Res>? get config {
    if (_self.config == null) {
    return null;
  }

  return $BusinessConfigCopyWith<$Res>(_self.config!, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}

/// @nodoc


class BusinessSettingsSaved implements BusinessSettingsState {
  const BusinessSettingsSaved({required this.config});
  

 final  BusinessConfig config;

/// Create a copy of BusinessSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessSettingsSavedCopyWith<BusinessSettingsSaved> get copyWith => _$BusinessSettingsSavedCopyWithImpl<BusinessSettingsSaved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessSettingsSaved&&(identical(other.config, config) || other.config == config));
}


@override
int get hashCode => Object.hash(runtimeType,config);

@override
String toString() {
  return 'BusinessSettingsState.saved(config: $config)';
}


}

/// @nodoc
abstract mixin class $BusinessSettingsSavedCopyWith<$Res> implements $BusinessSettingsStateCopyWith<$Res> {
  factory $BusinessSettingsSavedCopyWith(BusinessSettingsSaved value, $Res Function(BusinessSettingsSaved) _then) = _$BusinessSettingsSavedCopyWithImpl;
@useResult
$Res call({
 BusinessConfig config
});


$BusinessConfigCopyWith<$Res> get config;

}
/// @nodoc
class _$BusinessSettingsSavedCopyWithImpl<$Res>
    implements $BusinessSettingsSavedCopyWith<$Res> {
  _$BusinessSettingsSavedCopyWithImpl(this._self, this._then);

  final BusinessSettingsSaved _self;
  final $Res Function(BusinessSettingsSaved) _then;

/// Create a copy of BusinessSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? config = null,}) {
  return _then(BusinessSettingsSaved(
config: null == config ? _self.config : config // ignore: cast_nullable_to_non_nullable
as BusinessConfig,
  ));
}

/// Create a copy of BusinessSettingsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BusinessConfigCopyWith<$Res> get config {
  
  return $BusinessConfigCopyWith<$Res>(_self.config, (value) {
    return _then(_self.copyWith(config: value));
  });
}
}

/// @nodoc


class BusinessSettingsError implements BusinessSettingsState {
  const BusinessSettingsError({required this.message});
  

 final  String message;

/// Create a copy of BusinessSettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BusinessSettingsErrorCopyWith<BusinessSettingsError> get copyWith => _$BusinessSettingsErrorCopyWithImpl<BusinessSettingsError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BusinessSettingsError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'BusinessSettingsState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $BusinessSettingsErrorCopyWith<$Res> implements $BusinessSettingsStateCopyWith<$Res> {
  factory $BusinessSettingsErrorCopyWith(BusinessSettingsError value, $Res Function(BusinessSettingsError) _then) = _$BusinessSettingsErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$BusinessSettingsErrorCopyWithImpl<$Res>
    implements $BusinessSettingsErrorCopyWith<$Res> {
  _$BusinessSettingsErrorCopyWithImpl(this._self, this._then);

  final BusinessSettingsError _self;
  final $Res Function(BusinessSettingsError) _then;

/// Create a copy of BusinessSettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(BusinessSettingsError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
