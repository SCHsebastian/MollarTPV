// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payment_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaymentEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PaymentEvent()';
}


}

/// @nodoc
class $PaymentEventCopyWith<$Res>  {
$PaymentEventCopyWith(PaymentEvent _, $Res Function(PaymentEvent) __);
}


/// Adds pattern-matching-related methods to [PaymentEvent].
extension PaymentEventPatterns on PaymentEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PaymentMethodSelected value)?  methodSelected,TResult Function( PaymentAmountUpdated value)?  amountUpdated,TResult Function( PaymentQuickAmountPressed value)?  quickAmountPressed,TResult Function( PaymentExactAmountPressed value)?  exactAmountPressed,TResult Function( PaymentSplitEntryConfirmed value)?  splitEntryConfirmed,TResult Function( PaymentSplitEntryRemoved value)?  splitEntryRemoved,TResult Function( PaymentRestAmountPressed value)?  restAmountPressed,TResult Function( PaymentDigitPressed value)?  digitPressed,TResult Function( PaymentBackspacePressed value)?  backspacePressed,TResult Function( PaymentClearPressed value)?  clearPressed,TResult Function( PaymentSplitModeToggled value)?  splitModeToggled,TResult Function( PaymentConfirmPressed value)?  confirmPressed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PaymentMethodSelected() when methodSelected != null:
return methodSelected(_that);case PaymentAmountUpdated() when amountUpdated != null:
return amountUpdated(_that);case PaymentQuickAmountPressed() when quickAmountPressed != null:
return quickAmountPressed(_that);case PaymentExactAmountPressed() when exactAmountPressed != null:
return exactAmountPressed(_that);case PaymentSplitEntryConfirmed() when splitEntryConfirmed != null:
return splitEntryConfirmed(_that);case PaymentSplitEntryRemoved() when splitEntryRemoved != null:
return splitEntryRemoved(_that);case PaymentRestAmountPressed() when restAmountPressed != null:
return restAmountPressed(_that);case PaymentDigitPressed() when digitPressed != null:
return digitPressed(_that);case PaymentBackspacePressed() when backspacePressed != null:
return backspacePressed(_that);case PaymentClearPressed() when clearPressed != null:
return clearPressed(_that);case PaymentSplitModeToggled() when splitModeToggled != null:
return splitModeToggled(_that);case PaymentConfirmPressed() when confirmPressed != null:
return confirmPressed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PaymentMethodSelected value)  methodSelected,required TResult Function( PaymentAmountUpdated value)  amountUpdated,required TResult Function( PaymentQuickAmountPressed value)  quickAmountPressed,required TResult Function( PaymentExactAmountPressed value)  exactAmountPressed,required TResult Function( PaymentSplitEntryConfirmed value)  splitEntryConfirmed,required TResult Function( PaymentSplitEntryRemoved value)  splitEntryRemoved,required TResult Function( PaymentRestAmountPressed value)  restAmountPressed,required TResult Function( PaymentDigitPressed value)  digitPressed,required TResult Function( PaymentBackspacePressed value)  backspacePressed,required TResult Function( PaymentClearPressed value)  clearPressed,required TResult Function( PaymentSplitModeToggled value)  splitModeToggled,required TResult Function( PaymentConfirmPressed value)  confirmPressed,}){
final _that = this;
switch (_that) {
case PaymentMethodSelected():
return methodSelected(_that);case PaymentAmountUpdated():
return amountUpdated(_that);case PaymentQuickAmountPressed():
return quickAmountPressed(_that);case PaymentExactAmountPressed():
return exactAmountPressed(_that);case PaymentSplitEntryConfirmed():
return splitEntryConfirmed(_that);case PaymentSplitEntryRemoved():
return splitEntryRemoved(_that);case PaymentRestAmountPressed():
return restAmountPressed(_that);case PaymentDigitPressed():
return digitPressed(_that);case PaymentBackspacePressed():
return backspacePressed(_that);case PaymentClearPressed():
return clearPressed(_that);case PaymentSplitModeToggled():
return splitModeToggled(_that);case PaymentConfirmPressed():
return confirmPressed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PaymentMethodSelected value)?  methodSelected,TResult? Function( PaymentAmountUpdated value)?  amountUpdated,TResult? Function( PaymentQuickAmountPressed value)?  quickAmountPressed,TResult? Function( PaymentExactAmountPressed value)?  exactAmountPressed,TResult? Function( PaymentSplitEntryConfirmed value)?  splitEntryConfirmed,TResult? Function( PaymentSplitEntryRemoved value)?  splitEntryRemoved,TResult? Function( PaymentRestAmountPressed value)?  restAmountPressed,TResult? Function( PaymentDigitPressed value)?  digitPressed,TResult? Function( PaymentBackspacePressed value)?  backspacePressed,TResult? Function( PaymentClearPressed value)?  clearPressed,TResult? Function( PaymentSplitModeToggled value)?  splitModeToggled,TResult? Function( PaymentConfirmPressed value)?  confirmPressed,}){
final _that = this;
switch (_that) {
case PaymentMethodSelected() when methodSelected != null:
return methodSelected(_that);case PaymentAmountUpdated() when amountUpdated != null:
return amountUpdated(_that);case PaymentQuickAmountPressed() when quickAmountPressed != null:
return quickAmountPressed(_that);case PaymentExactAmountPressed() when exactAmountPressed != null:
return exactAmountPressed(_that);case PaymentSplitEntryConfirmed() when splitEntryConfirmed != null:
return splitEntryConfirmed(_that);case PaymentSplitEntryRemoved() when splitEntryRemoved != null:
return splitEntryRemoved(_that);case PaymentRestAmountPressed() when restAmountPressed != null:
return restAmountPressed(_that);case PaymentDigitPressed() when digitPressed != null:
return digitPressed(_that);case PaymentBackspacePressed() when backspacePressed != null:
return backspacePressed(_that);case PaymentClearPressed() when clearPressed != null:
return clearPressed(_that);case PaymentSplitModeToggled() when splitModeToggled != null:
return splitModeToggled(_that);case PaymentConfirmPressed() when confirmPressed != null:
return confirmPressed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( PaymentMethod method)?  methodSelected,TResult Function( double amount)?  amountUpdated,TResult Function( double amount)?  quickAmountPressed,TResult Function()?  exactAmountPressed,TResult Function()?  splitEntryConfirmed,TResult Function( int index)?  splitEntryRemoved,TResult Function()?  restAmountPressed,TResult Function( String digit)?  digitPressed,TResult Function()?  backspacePressed,TResult Function()?  clearPressed,TResult Function( bool enabled)?  splitModeToggled,TResult Function()?  confirmPressed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PaymentMethodSelected() when methodSelected != null:
return methodSelected(_that.method);case PaymentAmountUpdated() when amountUpdated != null:
return amountUpdated(_that.amount);case PaymentQuickAmountPressed() when quickAmountPressed != null:
return quickAmountPressed(_that.amount);case PaymentExactAmountPressed() when exactAmountPressed != null:
return exactAmountPressed();case PaymentSplitEntryConfirmed() when splitEntryConfirmed != null:
return splitEntryConfirmed();case PaymentSplitEntryRemoved() when splitEntryRemoved != null:
return splitEntryRemoved(_that.index);case PaymentRestAmountPressed() when restAmountPressed != null:
return restAmountPressed();case PaymentDigitPressed() when digitPressed != null:
return digitPressed(_that.digit);case PaymentBackspacePressed() when backspacePressed != null:
return backspacePressed();case PaymentClearPressed() when clearPressed != null:
return clearPressed();case PaymentSplitModeToggled() when splitModeToggled != null:
return splitModeToggled(_that.enabled);case PaymentConfirmPressed() when confirmPressed != null:
return confirmPressed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( PaymentMethod method)  methodSelected,required TResult Function( double amount)  amountUpdated,required TResult Function( double amount)  quickAmountPressed,required TResult Function()  exactAmountPressed,required TResult Function()  splitEntryConfirmed,required TResult Function( int index)  splitEntryRemoved,required TResult Function()  restAmountPressed,required TResult Function( String digit)  digitPressed,required TResult Function()  backspacePressed,required TResult Function()  clearPressed,required TResult Function( bool enabled)  splitModeToggled,required TResult Function()  confirmPressed,}) {final _that = this;
switch (_that) {
case PaymentMethodSelected():
return methodSelected(_that.method);case PaymentAmountUpdated():
return amountUpdated(_that.amount);case PaymentQuickAmountPressed():
return quickAmountPressed(_that.amount);case PaymentExactAmountPressed():
return exactAmountPressed();case PaymentSplitEntryConfirmed():
return splitEntryConfirmed();case PaymentSplitEntryRemoved():
return splitEntryRemoved(_that.index);case PaymentRestAmountPressed():
return restAmountPressed();case PaymentDigitPressed():
return digitPressed(_that.digit);case PaymentBackspacePressed():
return backspacePressed();case PaymentClearPressed():
return clearPressed();case PaymentSplitModeToggled():
return splitModeToggled(_that.enabled);case PaymentConfirmPressed():
return confirmPressed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( PaymentMethod method)?  methodSelected,TResult? Function( double amount)?  amountUpdated,TResult? Function( double amount)?  quickAmountPressed,TResult? Function()?  exactAmountPressed,TResult? Function()?  splitEntryConfirmed,TResult? Function( int index)?  splitEntryRemoved,TResult? Function()?  restAmountPressed,TResult? Function( String digit)?  digitPressed,TResult? Function()?  backspacePressed,TResult? Function()?  clearPressed,TResult? Function( bool enabled)?  splitModeToggled,TResult? Function()?  confirmPressed,}) {final _that = this;
switch (_that) {
case PaymentMethodSelected() when methodSelected != null:
return methodSelected(_that.method);case PaymentAmountUpdated() when amountUpdated != null:
return amountUpdated(_that.amount);case PaymentQuickAmountPressed() when quickAmountPressed != null:
return quickAmountPressed(_that.amount);case PaymentExactAmountPressed() when exactAmountPressed != null:
return exactAmountPressed();case PaymentSplitEntryConfirmed() when splitEntryConfirmed != null:
return splitEntryConfirmed();case PaymentSplitEntryRemoved() when splitEntryRemoved != null:
return splitEntryRemoved(_that.index);case PaymentRestAmountPressed() when restAmountPressed != null:
return restAmountPressed();case PaymentDigitPressed() when digitPressed != null:
return digitPressed(_that.digit);case PaymentBackspacePressed() when backspacePressed != null:
return backspacePressed();case PaymentClearPressed() when clearPressed != null:
return clearPressed();case PaymentSplitModeToggled() when splitModeToggled != null:
return splitModeToggled(_that.enabled);case PaymentConfirmPressed() when confirmPressed != null:
return confirmPressed();case _:
  return null;

}
}

}

/// @nodoc


class PaymentMethodSelected implements PaymentEvent {
  const PaymentMethodSelected(this.method);
  

 final  PaymentMethod method;

/// Create a copy of PaymentEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentMethodSelectedCopyWith<PaymentMethodSelected> get copyWith => _$PaymentMethodSelectedCopyWithImpl<PaymentMethodSelected>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentMethodSelected&&(identical(other.method, method) || other.method == method));
}


@override
int get hashCode => Object.hash(runtimeType,method);

@override
String toString() {
  return 'PaymentEvent.methodSelected(method: $method)';
}


}

/// @nodoc
abstract mixin class $PaymentMethodSelectedCopyWith<$Res> implements $PaymentEventCopyWith<$Res> {
  factory $PaymentMethodSelectedCopyWith(PaymentMethodSelected value, $Res Function(PaymentMethodSelected) _then) = _$PaymentMethodSelectedCopyWithImpl;
@useResult
$Res call({
 PaymentMethod method
});




}
/// @nodoc
class _$PaymentMethodSelectedCopyWithImpl<$Res>
    implements $PaymentMethodSelectedCopyWith<$Res> {
  _$PaymentMethodSelectedCopyWithImpl(this._self, this._then);

  final PaymentMethodSelected _self;
  final $Res Function(PaymentMethodSelected) _then;

/// Create a copy of PaymentEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? method = null,}) {
  return _then(PaymentMethodSelected(
null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PaymentMethod,
  ));
}


}

/// @nodoc


class PaymentAmountUpdated implements PaymentEvent {
  const PaymentAmountUpdated(this.amount);
  

 final  double amount;

/// Create a copy of PaymentEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentAmountUpdatedCopyWith<PaymentAmountUpdated> get copyWith => _$PaymentAmountUpdatedCopyWithImpl<PaymentAmountUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentAmountUpdated&&(identical(other.amount, amount) || other.amount == amount));
}


@override
int get hashCode => Object.hash(runtimeType,amount);

@override
String toString() {
  return 'PaymentEvent.amountUpdated(amount: $amount)';
}


}

/// @nodoc
abstract mixin class $PaymentAmountUpdatedCopyWith<$Res> implements $PaymentEventCopyWith<$Res> {
  factory $PaymentAmountUpdatedCopyWith(PaymentAmountUpdated value, $Res Function(PaymentAmountUpdated) _then) = _$PaymentAmountUpdatedCopyWithImpl;
@useResult
$Res call({
 double amount
});




}
/// @nodoc
class _$PaymentAmountUpdatedCopyWithImpl<$Res>
    implements $PaymentAmountUpdatedCopyWith<$Res> {
  _$PaymentAmountUpdatedCopyWithImpl(this._self, this._then);

  final PaymentAmountUpdated _self;
  final $Res Function(PaymentAmountUpdated) _then;

/// Create a copy of PaymentEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? amount = null,}) {
  return _then(PaymentAmountUpdated(
null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class PaymentQuickAmountPressed implements PaymentEvent {
  const PaymentQuickAmountPressed(this.amount);
  

 final  double amount;

/// Create a copy of PaymentEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentQuickAmountPressedCopyWith<PaymentQuickAmountPressed> get copyWith => _$PaymentQuickAmountPressedCopyWithImpl<PaymentQuickAmountPressed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentQuickAmountPressed&&(identical(other.amount, amount) || other.amount == amount));
}


@override
int get hashCode => Object.hash(runtimeType,amount);

@override
String toString() {
  return 'PaymentEvent.quickAmountPressed(amount: $amount)';
}


}

/// @nodoc
abstract mixin class $PaymentQuickAmountPressedCopyWith<$Res> implements $PaymentEventCopyWith<$Res> {
  factory $PaymentQuickAmountPressedCopyWith(PaymentQuickAmountPressed value, $Res Function(PaymentQuickAmountPressed) _then) = _$PaymentQuickAmountPressedCopyWithImpl;
@useResult
$Res call({
 double amount
});




}
/// @nodoc
class _$PaymentQuickAmountPressedCopyWithImpl<$Res>
    implements $PaymentQuickAmountPressedCopyWith<$Res> {
  _$PaymentQuickAmountPressedCopyWithImpl(this._self, this._then);

  final PaymentQuickAmountPressed _self;
  final $Res Function(PaymentQuickAmountPressed) _then;

/// Create a copy of PaymentEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? amount = null,}) {
  return _then(PaymentQuickAmountPressed(
null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class PaymentExactAmountPressed implements PaymentEvent {
  const PaymentExactAmountPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentExactAmountPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PaymentEvent.exactAmountPressed()';
}


}




/// @nodoc


class PaymentSplitEntryConfirmed implements PaymentEvent {
  const PaymentSplitEntryConfirmed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentSplitEntryConfirmed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PaymentEvent.splitEntryConfirmed()';
}


}




/// @nodoc


class PaymentSplitEntryRemoved implements PaymentEvent {
  const PaymentSplitEntryRemoved(this.index);
  

 final  int index;

/// Create a copy of PaymentEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentSplitEntryRemovedCopyWith<PaymentSplitEntryRemoved> get copyWith => _$PaymentSplitEntryRemovedCopyWithImpl<PaymentSplitEntryRemoved>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentSplitEntryRemoved&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode => Object.hash(runtimeType,index);

@override
String toString() {
  return 'PaymentEvent.splitEntryRemoved(index: $index)';
}


}

/// @nodoc
abstract mixin class $PaymentSplitEntryRemovedCopyWith<$Res> implements $PaymentEventCopyWith<$Res> {
  factory $PaymentSplitEntryRemovedCopyWith(PaymentSplitEntryRemoved value, $Res Function(PaymentSplitEntryRemoved) _then) = _$PaymentSplitEntryRemovedCopyWithImpl;
@useResult
$Res call({
 int index
});




}
/// @nodoc
class _$PaymentSplitEntryRemovedCopyWithImpl<$Res>
    implements $PaymentSplitEntryRemovedCopyWith<$Res> {
  _$PaymentSplitEntryRemovedCopyWithImpl(this._self, this._then);

  final PaymentSplitEntryRemoved _self;
  final $Res Function(PaymentSplitEntryRemoved) _then;

/// Create a copy of PaymentEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? index = null,}) {
  return _then(PaymentSplitEntryRemoved(
null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class PaymentRestAmountPressed implements PaymentEvent {
  const PaymentRestAmountPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentRestAmountPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PaymentEvent.restAmountPressed()';
}


}




/// @nodoc


class PaymentDigitPressed implements PaymentEvent {
  const PaymentDigitPressed(this.digit);
  

 final  String digit;

/// Create a copy of PaymentEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentDigitPressedCopyWith<PaymentDigitPressed> get copyWith => _$PaymentDigitPressedCopyWithImpl<PaymentDigitPressed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentDigitPressed&&(identical(other.digit, digit) || other.digit == digit));
}


@override
int get hashCode => Object.hash(runtimeType,digit);

@override
String toString() {
  return 'PaymentEvent.digitPressed(digit: $digit)';
}


}

/// @nodoc
abstract mixin class $PaymentDigitPressedCopyWith<$Res> implements $PaymentEventCopyWith<$Res> {
  factory $PaymentDigitPressedCopyWith(PaymentDigitPressed value, $Res Function(PaymentDigitPressed) _then) = _$PaymentDigitPressedCopyWithImpl;
@useResult
$Res call({
 String digit
});




}
/// @nodoc
class _$PaymentDigitPressedCopyWithImpl<$Res>
    implements $PaymentDigitPressedCopyWith<$Res> {
  _$PaymentDigitPressedCopyWithImpl(this._self, this._then);

  final PaymentDigitPressed _self;
  final $Res Function(PaymentDigitPressed) _then;

/// Create a copy of PaymentEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? digit = null,}) {
  return _then(PaymentDigitPressed(
null == digit ? _self.digit : digit // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class PaymentBackspacePressed implements PaymentEvent {
  const PaymentBackspacePressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentBackspacePressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PaymentEvent.backspacePressed()';
}


}




/// @nodoc


class PaymentClearPressed implements PaymentEvent {
  const PaymentClearPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentClearPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PaymentEvent.clearPressed()';
}


}




/// @nodoc


class PaymentSplitModeToggled implements PaymentEvent {
  const PaymentSplitModeToggled({required this.enabled});
  

 final  bool enabled;

/// Create a copy of PaymentEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentSplitModeToggledCopyWith<PaymentSplitModeToggled> get copyWith => _$PaymentSplitModeToggledCopyWithImpl<PaymentSplitModeToggled>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentSplitModeToggled&&(identical(other.enabled, enabled) || other.enabled == enabled));
}


@override
int get hashCode => Object.hash(runtimeType,enabled);

@override
String toString() {
  return 'PaymentEvent.splitModeToggled(enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class $PaymentSplitModeToggledCopyWith<$Res> implements $PaymentEventCopyWith<$Res> {
  factory $PaymentSplitModeToggledCopyWith(PaymentSplitModeToggled value, $Res Function(PaymentSplitModeToggled) _then) = _$PaymentSplitModeToggledCopyWithImpl;
@useResult
$Res call({
 bool enabled
});




}
/// @nodoc
class _$PaymentSplitModeToggledCopyWithImpl<$Res>
    implements $PaymentSplitModeToggledCopyWith<$Res> {
  _$PaymentSplitModeToggledCopyWithImpl(this._self, this._then);

  final PaymentSplitModeToggled _self;
  final $Res Function(PaymentSplitModeToggled) _then;

/// Create a copy of PaymentEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? enabled = null,}) {
  return _then(PaymentSplitModeToggled(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class PaymentConfirmPressed implements PaymentEvent {
  const PaymentConfirmPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentConfirmPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'PaymentEvent.confirmPressed()';
}


}




// dart format on
