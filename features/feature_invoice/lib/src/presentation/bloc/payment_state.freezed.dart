// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payment_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaymentState {

 double get total; PaymentMethod get activeMethod; List<PaymentEntry> get entries; String get currentInput; bool get isSplitMode;/// When non-null the payment has been confirmed and the UI should
/// pop with these entries.
 List<PaymentEntry>? get confirmedEntries;
/// Create a copy of PaymentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentStateCopyWith<PaymentState> get copyWith => _$PaymentStateCopyWithImpl<PaymentState>(this as PaymentState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentState&&(identical(other.total, total) || other.total == total)&&(identical(other.activeMethod, activeMethod) || other.activeMethod == activeMethod)&&const DeepCollectionEquality().equals(other.entries, entries)&&(identical(other.currentInput, currentInput) || other.currentInput == currentInput)&&(identical(other.isSplitMode, isSplitMode) || other.isSplitMode == isSplitMode)&&const DeepCollectionEquality().equals(other.confirmedEntries, confirmedEntries));
}


@override
int get hashCode => Object.hash(runtimeType,total,activeMethod,const DeepCollectionEquality().hash(entries),currentInput,isSplitMode,const DeepCollectionEquality().hash(confirmedEntries));

@override
String toString() {
  return 'PaymentState(total: $total, activeMethod: $activeMethod, entries: $entries, currentInput: $currentInput, isSplitMode: $isSplitMode, confirmedEntries: $confirmedEntries)';
}


}

/// @nodoc
abstract mixin class $PaymentStateCopyWith<$Res>  {
  factory $PaymentStateCopyWith(PaymentState value, $Res Function(PaymentState) _then) = _$PaymentStateCopyWithImpl;
@useResult
$Res call({
 double total, PaymentMethod activeMethod, List<PaymentEntry> entries, String currentInput, bool isSplitMode, List<PaymentEntry>? confirmedEntries
});




}
/// @nodoc
class _$PaymentStateCopyWithImpl<$Res>
    implements $PaymentStateCopyWith<$Res> {
  _$PaymentStateCopyWithImpl(this._self, this._then);

  final PaymentState _self;
  final $Res Function(PaymentState) _then;

/// Create a copy of PaymentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? activeMethod = null,Object? entries = null,Object? currentInput = null,Object? isSplitMode = null,Object? confirmedEntries = freezed,}) {
  return _then(_self.copyWith(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,activeMethod: null == activeMethod ? _self.activeMethod : activeMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<PaymentEntry>,currentInput: null == currentInput ? _self.currentInput : currentInput // ignore: cast_nullable_to_non_nullable
as String,isSplitMode: null == isSplitMode ? _self.isSplitMode : isSplitMode // ignore: cast_nullable_to_non_nullable
as bool,confirmedEntries: freezed == confirmedEntries ? _self.confirmedEntries : confirmedEntries // ignore: cast_nullable_to_non_nullable
as List<PaymentEntry>?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentState].
extension PaymentStatePatterns on PaymentState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PaymentState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PaymentState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PaymentState value)  $default,){
final _that = this;
switch (_that) {
case _PaymentState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PaymentState value)?  $default,){
final _that = this;
switch (_that) {
case _PaymentState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double total,  PaymentMethod activeMethod,  List<PaymentEntry> entries,  String currentInput,  bool isSplitMode,  List<PaymentEntry>? confirmedEntries)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PaymentState() when $default != null:
return $default(_that.total,_that.activeMethod,_that.entries,_that.currentInput,_that.isSplitMode,_that.confirmedEntries);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double total,  PaymentMethod activeMethod,  List<PaymentEntry> entries,  String currentInput,  bool isSplitMode,  List<PaymentEntry>? confirmedEntries)  $default,) {final _that = this;
switch (_that) {
case _PaymentState():
return $default(_that.total,_that.activeMethod,_that.entries,_that.currentInput,_that.isSplitMode,_that.confirmedEntries);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double total,  PaymentMethod activeMethod,  List<PaymentEntry> entries,  String currentInput,  bool isSplitMode,  List<PaymentEntry>? confirmedEntries)?  $default,) {final _that = this;
switch (_that) {
case _PaymentState() when $default != null:
return $default(_that.total,_that.activeMethod,_that.entries,_that.currentInput,_that.isSplitMode,_that.confirmedEntries);case _:
  return null;

}
}

}

/// @nodoc


class _PaymentState extends PaymentState {
  const _PaymentState({required this.total, this.activeMethod = PaymentMethod.cash, final  List<PaymentEntry> entries = const [], this.currentInput = '', this.isSplitMode = false, final  List<PaymentEntry>? confirmedEntries}): _entries = entries,_confirmedEntries = confirmedEntries,super._();
  

@override final  double total;
@override@JsonKey() final  PaymentMethod activeMethod;
 final  List<PaymentEntry> _entries;
@override@JsonKey() List<PaymentEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

@override@JsonKey() final  String currentInput;
@override@JsonKey() final  bool isSplitMode;
/// When non-null the payment has been confirmed and the UI should
/// pop with these entries.
 final  List<PaymentEntry>? _confirmedEntries;
/// When non-null the payment has been confirmed and the UI should
/// pop with these entries.
@override List<PaymentEntry>? get confirmedEntries {
  final value = _confirmedEntries;
  if (value == null) return null;
  if (_confirmedEntries is EqualUnmodifiableListView) return _confirmedEntries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of PaymentState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PaymentStateCopyWith<_PaymentState> get copyWith => __$PaymentStateCopyWithImpl<_PaymentState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PaymentState&&(identical(other.total, total) || other.total == total)&&(identical(other.activeMethod, activeMethod) || other.activeMethod == activeMethod)&&const DeepCollectionEquality().equals(other._entries, _entries)&&(identical(other.currentInput, currentInput) || other.currentInput == currentInput)&&(identical(other.isSplitMode, isSplitMode) || other.isSplitMode == isSplitMode)&&const DeepCollectionEquality().equals(other._confirmedEntries, _confirmedEntries));
}


@override
int get hashCode => Object.hash(runtimeType,total,activeMethod,const DeepCollectionEquality().hash(_entries),currentInput,isSplitMode,const DeepCollectionEquality().hash(_confirmedEntries));

@override
String toString() {
  return 'PaymentState(total: $total, activeMethod: $activeMethod, entries: $entries, currentInput: $currentInput, isSplitMode: $isSplitMode, confirmedEntries: $confirmedEntries)';
}


}

/// @nodoc
abstract mixin class _$PaymentStateCopyWith<$Res> implements $PaymentStateCopyWith<$Res> {
  factory _$PaymentStateCopyWith(_PaymentState value, $Res Function(_PaymentState) _then) = __$PaymentStateCopyWithImpl;
@override @useResult
$Res call({
 double total, PaymentMethod activeMethod, List<PaymentEntry> entries, String currentInput, bool isSplitMode, List<PaymentEntry>? confirmedEntries
});




}
/// @nodoc
class __$PaymentStateCopyWithImpl<$Res>
    implements _$PaymentStateCopyWith<$Res> {
  __$PaymentStateCopyWithImpl(this._self, this._then);

  final _PaymentState _self;
  final $Res Function(_PaymentState) _then;

/// Create a copy of PaymentState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? activeMethod = null,Object? entries = null,Object? currentInput = null,Object? isSplitMode = null,Object? confirmedEntries = freezed,}) {
  return _then(_PaymentState(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,activeMethod: null == activeMethod ? _self.activeMethod : activeMethod // ignore: cast_nullable_to_non_nullable
as PaymentMethod,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<PaymentEntry>,currentInput: null == currentInput ? _self.currentInput : currentInput // ignore: cast_nullable_to_non_nullable
as String,isSplitMode: null == isSplitMode ? _self.isSplitMode : isSplitMode // ignore: cast_nullable_to_non_nullable
as bool,confirmedEntries: freezed == confirmedEntries ? _self._confirmedEntries : confirmedEntries // ignore: cast_nullable_to_non_nullable
as List<PaymentEntry>?,
  ));
}


}

// dart format on
