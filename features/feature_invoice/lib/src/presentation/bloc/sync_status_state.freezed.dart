// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_status_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncStatusState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStatusState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SyncStatusState()';
}


}

/// @nodoc
class $SyncStatusStateCopyWith<$Res>  {
$SyncStatusStateCopyWith(SyncStatusState _, $Res Function(SyncStatusState) __);
}


/// Adds pattern-matching-related methods to [SyncStatusState].
extension SyncStatusStatePatterns on SyncStatusState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SyncStatusInitial value)?  initial,TResult Function( SyncStatusLoading value)?  loading,TResult Function( SyncStatusLoaded value)?  loaded,TResult Function( SyncStatusError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SyncStatusInitial() when initial != null:
return initial(_that);case SyncStatusLoading() when loading != null:
return loading(_that);case SyncStatusLoaded() when loaded != null:
return loaded(_that);case SyncStatusError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SyncStatusInitial value)  initial,required TResult Function( SyncStatusLoading value)  loading,required TResult Function( SyncStatusLoaded value)  loaded,required TResult Function( SyncStatusError value)  error,}){
final _that = this;
switch (_that) {
case SyncStatusInitial():
return initial(_that);case SyncStatusLoading():
return loading(_that);case SyncStatusLoaded():
return loaded(_that);case SyncStatusError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SyncStatusInitial value)?  initial,TResult? Function( SyncStatusLoading value)?  loading,TResult? Function( SyncStatusLoaded value)?  loaded,TResult? Function( SyncStatusError value)?  error,}){
final _that = this;
switch (_that) {
case SyncStatusInitial() when initial != null:
return initial(_that);case SyncStatusLoading() when loading != null:
return loading(_that);case SyncStatusLoaded() when loaded != null:
return loaded(_that);case SyncStatusError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( SubmissionQueueStatus queueStatus,  List<SubmissionEntry> failedSubmissions)?  loaded,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SyncStatusInitial() when initial != null:
return initial();case SyncStatusLoading() when loading != null:
return loading();case SyncStatusLoaded() when loaded != null:
return loaded(_that.queueStatus,_that.failedSubmissions);case SyncStatusError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( SubmissionQueueStatus queueStatus,  List<SubmissionEntry> failedSubmissions)  loaded,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case SyncStatusInitial():
return initial();case SyncStatusLoading():
return loading();case SyncStatusLoaded():
return loaded(_that.queueStatus,_that.failedSubmissions);case SyncStatusError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( SubmissionQueueStatus queueStatus,  List<SubmissionEntry> failedSubmissions)?  loaded,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case SyncStatusInitial() when initial != null:
return initial();case SyncStatusLoading() when loading != null:
return loading();case SyncStatusLoaded() when loaded != null:
return loaded(_that.queueStatus,_that.failedSubmissions);case SyncStatusError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class SyncStatusInitial implements SyncStatusState {
  const SyncStatusInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStatusInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SyncStatusState.initial()';
}


}




/// @nodoc


class SyncStatusLoading implements SyncStatusState {
  const SyncStatusLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStatusLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SyncStatusState.loading()';
}


}




/// @nodoc


class SyncStatusLoaded implements SyncStatusState {
  const SyncStatusLoaded({required this.queueStatus, final  List<SubmissionEntry> failedSubmissions = const []}): _failedSubmissions = failedSubmissions;
  

 final  SubmissionQueueStatus queueStatus;
 final  List<SubmissionEntry> _failedSubmissions;
@JsonKey() List<SubmissionEntry> get failedSubmissions {
  if (_failedSubmissions is EqualUnmodifiableListView) return _failedSubmissions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_failedSubmissions);
}


/// Create a copy of SyncStatusState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncStatusLoadedCopyWith<SyncStatusLoaded> get copyWith => _$SyncStatusLoadedCopyWithImpl<SyncStatusLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStatusLoaded&&(identical(other.queueStatus, queueStatus) || other.queueStatus == queueStatus)&&const DeepCollectionEquality().equals(other._failedSubmissions, _failedSubmissions));
}


@override
int get hashCode => Object.hash(runtimeType,queueStatus,const DeepCollectionEquality().hash(_failedSubmissions));

@override
String toString() {
  return 'SyncStatusState.loaded(queueStatus: $queueStatus, failedSubmissions: $failedSubmissions)';
}


}

/// @nodoc
abstract mixin class $SyncStatusLoadedCopyWith<$Res> implements $SyncStatusStateCopyWith<$Res> {
  factory $SyncStatusLoadedCopyWith(SyncStatusLoaded value, $Res Function(SyncStatusLoaded) _then) = _$SyncStatusLoadedCopyWithImpl;
@useResult
$Res call({
 SubmissionQueueStatus queueStatus, List<SubmissionEntry> failedSubmissions
});




}
/// @nodoc
class _$SyncStatusLoadedCopyWithImpl<$Res>
    implements $SyncStatusLoadedCopyWith<$Res> {
  _$SyncStatusLoadedCopyWithImpl(this._self, this._then);

  final SyncStatusLoaded _self;
  final $Res Function(SyncStatusLoaded) _then;

/// Create a copy of SyncStatusState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? queueStatus = null,Object? failedSubmissions = null,}) {
  return _then(SyncStatusLoaded(
queueStatus: null == queueStatus ? _self.queueStatus : queueStatus // ignore: cast_nullable_to_non_nullable
as SubmissionQueueStatus,failedSubmissions: null == failedSubmissions ? _self._failedSubmissions : failedSubmissions // ignore: cast_nullable_to_non_nullable
as List<SubmissionEntry>,
  ));
}


}

/// @nodoc


class SyncStatusError implements SyncStatusState {
  const SyncStatusError(this.message);
  

 final  String message;

/// Create a copy of SyncStatusState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SyncStatusErrorCopyWith<SyncStatusError> get copyWith => _$SyncStatusErrorCopyWithImpl<SyncStatusError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStatusError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'SyncStatusState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $SyncStatusErrorCopyWith<$Res> implements $SyncStatusStateCopyWith<$Res> {
  factory $SyncStatusErrorCopyWith(SyncStatusError value, $Res Function(SyncStatusError) _then) = _$SyncStatusErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$SyncStatusErrorCopyWithImpl<$Res>
    implements $SyncStatusErrorCopyWith<$Res> {
  _$SyncStatusErrorCopyWithImpl(this._self, this._then);

  final SyncStatusError _self;
  final $Res Function(SyncStatusError) _then;

/// Create a copy of SyncStatusState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(SyncStatusError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
