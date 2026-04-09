// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Device {

 DeviceId get deviceId; DeviceName get deviceName; DeviceRole get role; String get platform; String get appVersion; DateTime get lastSeenAt; DateTime get registeredAt;
/// Create a copy of Device
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceCopyWith<Device> get copyWith => _$DeviceCopyWithImpl<Device>(this as Device, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Device&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.role, role) || other.role == role)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt)&&(identical(other.registeredAt, registeredAt) || other.registeredAt == registeredAt));
}


@override
int get hashCode => Object.hash(runtimeType,deviceId,deviceName,role,platform,appVersion,lastSeenAt,registeredAt);

@override
String toString() {
  return 'Device(deviceId: $deviceId, deviceName: $deviceName, role: $role, platform: $platform, appVersion: $appVersion, lastSeenAt: $lastSeenAt, registeredAt: $registeredAt)';
}


}

/// @nodoc
abstract mixin class $DeviceCopyWith<$Res>  {
  factory $DeviceCopyWith(Device value, $Res Function(Device) _then) = _$DeviceCopyWithImpl;
@useResult
$Res call({
 DeviceId deviceId, DeviceName deviceName, DeviceRole role, String platform, String appVersion, DateTime lastSeenAt, DateTime registeredAt
});


$DeviceIdCopyWith<$Res> get deviceId;$DeviceNameCopyWith<$Res> get deviceName;

}
/// @nodoc
class _$DeviceCopyWithImpl<$Res>
    implements $DeviceCopyWith<$Res> {
  _$DeviceCopyWithImpl(this._self, this._then);

  final Device _self;
  final $Res Function(Device) _then;

/// Create a copy of Device
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceId = null,Object? deviceName = null,Object? role = null,Object? platform = null,Object? appVersion = null,Object? lastSeenAt = null,Object? registeredAt = null,}) {
  return _then(_self.copyWith(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as DeviceId,deviceName: null == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as DeviceName,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as DeviceRole,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String,appVersion: null == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String,lastSeenAt: null == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime,registeredAt: null == registeredAt ? _self.registeredAt : registeredAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of Device
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeviceIdCopyWith<$Res> get deviceId {
  
  return $DeviceIdCopyWith<$Res>(_self.deviceId, (value) {
    return _then(_self.copyWith(deviceId: value));
  });
}/// Create a copy of Device
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeviceNameCopyWith<$Res> get deviceName {
  
  return $DeviceNameCopyWith<$Res>(_self.deviceName, (value) {
    return _then(_self.copyWith(deviceName: value));
  });
}
}


/// Adds pattern-matching-related methods to [Device].
extension DevicePatterns on Device {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Device value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Device() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Device value)  $default,){
final _that = this;
switch (_that) {
case _Device():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Device value)?  $default,){
final _that = this;
switch (_that) {
case _Device() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DeviceId deviceId,  DeviceName deviceName,  DeviceRole role,  String platform,  String appVersion,  DateTime lastSeenAt,  DateTime registeredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Device() when $default != null:
return $default(_that.deviceId,_that.deviceName,_that.role,_that.platform,_that.appVersion,_that.lastSeenAt,_that.registeredAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DeviceId deviceId,  DeviceName deviceName,  DeviceRole role,  String platform,  String appVersion,  DateTime lastSeenAt,  DateTime registeredAt)  $default,) {final _that = this;
switch (_that) {
case _Device():
return $default(_that.deviceId,_that.deviceName,_that.role,_that.platform,_that.appVersion,_that.lastSeenAt,_that.registeredAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DeviceId deviceId,  DeviceName deviceName,  DeviceRole role,  String platform,  String appVersion,  DateTime lastSeenAt,  DateTime registeredAt)?  $default,) {final _that = this;
switch (_that) {
case _Device() when $default != null:
return $default(_that.deviceId,_that.deviceName,_that.role,_that.platform,_that.appVersion,_that.lastSeenAt,_that.registeredAt);case _:
  return null;

}
}

}

/// @nodoc


class _Device implements Device {
  const _Device({required this.deviceId, required this.deviceName, required this.role, required this.platform, required this.appVersion, required this.lastSeenAt, required this.registeredAt});
  

@override final  DeviceId deviceId;
@override final  DeviceName deviceName;
@override final  DeviceRole role;
@override final  String platform;
@override final  String appVersion;
@override final  DateTime lastSeenAt;
@override final  DateTime registeredAt;

/// Create a copy of Device
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceCopyWith<_Device> get copyWith => __$DeviceCopyWithImpl<_Device>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Device&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.deviceName, deviceName) || other.deviceName == deviceName)&&(identical(other.role, role) || other.role == role)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.appVersion, appVersion) || other.appVersion == appVersion)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt)&&(identical(other.registeredAt, registeredAt) || other.registeredAt == registeredAt));
}


@override
int get hashCode => Object.hash(runtimeType,deviceId,deviceName,role,platform,appVersion,lastSeenAt,registeredAt);

@override
String toString() {
  return 'Device(deviceId: $deviceId, deviceName: $deviceName, role: $role, platform: $platform, appVersion: $appVersion, lastSeenAt: $lastSeenAt, registeredAt: $registeredAt)';
}


}

/// @nodoc
abstract mixin class _$DeviceCopyWith<$Res> implements $DeviceCopyWith<$Res> {
  factory _$DeviceCopyWith(_Device value, $Res Function(_Device) _then) = __$DeviceCopyWithImpl;
@override @useResult
$Res call({
 DeviceId deviceId, DeviceName deviceName, DeviceRole role, String platform, String appVersion, DateTime lastSeenAt, DateTime registeredAt
});


@override $DeviceIdCopyWith<$Res> get deviceId;@override $DeviceNameCopyWith<$Res> get deviceName;

}
/// @nodoc
class __$DeviceCopyWithImpl<$Res>
    implements _$DeviceCopyWith<$Res> {
  __$DeviceCopyWithImpl(this._self, this._then);

  final _Device _self;
  final $Res Function(_Device) _then;

/// Create a copy of Device
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceId = null,Object? deviceName = null,Object? role = null,Object? platform = null,Object? appVersion = null,Object? lastSeenAt = null,Object? registeredAt = null,}) {
  return _then(_Device(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as DeviceId,deviceName: null == deviceName ? _self.deviceName : deviceName // ignore: cast_nullable_to_non_nullable
as DeviceName,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as DeviceRole,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as String,appVersion: null == appVersion ? _self.appVersion : appVersion // ignore: cast_nullable_to_non_nullable
as String,lastSeenAt: null == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime,registeredAt: null == registeredAt ? _self.registeredAt : registeredAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of Device
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeviceIdCopyWith<$Res> get deviceId {
  
  return $DeviceIdCopyWith<$Res>(_self.deviceId, (value) {
    return _then(_self.copyWith(deviceId: value));
  });
}/// Create a copy of Device
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeviceNameCopyWith<$Res> get deviceName {
  
  return $DeviceNameCopyWith<$Res>(_self.deviceName, (value) {
    return _then(_self.copyWith(deviceName: value));
  });
}
}

// dart format on
