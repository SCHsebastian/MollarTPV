// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sync_status_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SyncStatusEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStatusEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SyncStatusEvent()';
}


}

/// @nodoc
class $SyncStatusEventCopyWith<$Res>  {
$SyncStatusEventCopyWith(SyncStatusEvent _, $Res Function(SyncStatusEvent) __);
}


/// Adds pattern-matching-related methods to [SyncStatusEvent].
extension SyncStatusEventPatterns on SyncStatusEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SyncStatusStarted value)?  started,TResult Function( SyncStatusRefreshed value)?  refreshed,TResult Function( RetrySubmissionEvent value)?  retrySubmission,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SyncStatusStarted() when started != null:
return started(_that);case SyncStatusRefreshed() when refreshed != null:
return refreshed(_that);case RetrySubmissionEvent() when retrySubmission != null:
return retrySubmission(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SyncStatusStarted value)  started,required TResult Function( SyncStatusRefreshed value)  refreshed,required TResult Function( RetrySubmissionEvent value)  retrySubmission,}){
final _that = this;
switch (_that) {
case SyncStatusStarted():
return started(_that);case SyncStatusRefreshed():
return refreshed(_that);case RetrySubmissionEvent():
return retrySubmission(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SyncStatusStarted value)?  started,TResult? Function( SyncStatusRefreshed value)?  refreshed,TResult? Function( RetrySubmissionEvent value)?  retrySubmission,}){
final _that = this;
switch (_that) {
case SyncStatusStarted() when started != null:
return started(_that);case SyncStatusRefreshed() when refreshed != null:
return refreshed(_that);case RetrySubmissionEvent() when retrySubmission != null:
return retrySubmission(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  started,TResult Function()?  refreshed,TResult Function( String submissionId)?  retrySubmission,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SyncStatusStarted() when started != null:
return started();case SyncStatusRefreshed() when refreshed != null:
return refreshed();case RetrySubmissionEvent() when retrySubmission != null:
return retrySubmission(_that.submissionId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  started,required TResult Function()  refreshed,required TResult Function( String submissionId)  retrySubmission,}) {final _that = this;
switch (_that) {
case SyncStatusStarted():
return started();case SyncStatusRefreshed():
return refreshed();case RetrySubmissionEvent():
return retrySubmission(_that.submissionId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  started,TResult? Function()?  refreshed,TResult? Function( String submissionId)?  retrySubmission,}) {final _that = this;
switch (_that) {
case SyncStatusStarted() when started != null:
return started();case SyncStatusRefreshed() when refreshed != null:
return refreshed();case RetrySubmissionEvent() when retrySubmission != null:
return retrySubmission(_that.submissionId);case _:
  return null;

}
}

}

/// @nodoc


class SyncStatusStarted implements SyncStatusEvent {
  const SyncStatusStarted();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStatusStarted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SyncStatusEvent.started()';
}


}




/// @nodoc


class SyncStatusRefreshed implements SyncStatusEvent {
  const SyncStatusRefreshed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SyncStatusRefreshed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'SyncStatusEvent.refreshed()';
}


}




/// @nodoc


class RetrySubmissionEvent implements SyncStatusEvent {
  const RetrySubmissionEvent(this.submissionId);
  

 final  String submissionId;

/// Create a copy of SyncStatusEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RetrySubmissionEventCopyWith<RetrySubmissionEvent> get copyWith => _$RetrySubmissionEventCopyWithImpl<RetrySubmissionEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RetrySubmissionEvent&&(identical(other.submissionId, submissionId) || other.submissionId == submissionId));
}


@override
int get hashCode => Object.hash(runtimeType,submissionId);

@override
String toString() {
  return 'SyncStatusEvent.retrySubmission(submissionId: $submissionId)';
}


}

/// @nodoc
abstract mixin class $RetrySubmissionEventCopyWith<$Res> implements $SyncStatusEventCopyWith<$Res> {
  factory $RetrySubmissionEventCopyWith(RetrySubmissionEvent value, $Res Function(RetrySubmissionEvent) _then) = _$RetrySubmissionEventCopyWithImpl;
@useResult
$Res call({
 String submissionId
});




}
/// @nodoc
class _$RetrySubmissionEventCopyWithImpl<$Res>
    implements $RetrySubmissionEventCopyWith<$Res> {
  _$RetrySubmissionEventCopyWithImpl(this._self, this._then);

  final RetrySubmissionEvent _self;
  final $Res Function(RetrySubmissionEvent) _then;

/// Create a copy of SyncStatusEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? submissionId = null,}) {
  return _then(RetrySubmissionEvent(
null == submissionId ? _self.submissionId : submissionId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
