// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cart_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CartState {

/// All pending orders keyed by order number.
 Map<int, List<CartItem>> get orders;/// Currently active order number.
 int get activeOrderId;/// Next order number to assign.
 int get nextOrderId; bool get isProcessing; String? get checkoutError; String? get checkoutInvoiceId;/// When true, the UI should navigate to the client picker.
 bool get navigateToClientPicker;/// When true, checkout was blocked because F1 is required (> 3,000€).
 bool get f1Required;/// When true, the UI should show the payment bottom sheet.
 bool get showPaymentSheet;/// Change amount from the last successful checkout.
 double get checkoutChange;/// Client ID stored while waiting for payment confirmation (F1 flow).
 String? get pendingClientId;
/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CartStateCopyWith<CartState> get copyWith => _$CartStateCopyWithImpl<CartState>(this as CartState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CartState&&const DeepCollectionEquality().equals(other.orders, orders)&&(identical(other.activeOrderId, activeOrderId) || other.activeOrderId == activeOrderId)&&(identical(other.nextOrderId, nextOrderId) || other.nextOrderId == nextOrderId)&&(identical(other.isProcessing, isProcessing) || other.isProcessing == isProcessing)&&(identical(other.checkoutError, checkoutError) || other.checkoutError == checkoutError)&&(identical(other.checkoutInvoiceId, checkoutInvoiceId) || other.checkoutInvoiceId == checkoutInvoiceId)&&(identical(other.navigateToClientPicker, navigateToClientPicker) || other.navigateToClientPicker == navigateToClientPicker)&&(identical(other.f1Required, f1Required) || other.f1Required == f1Required)&&(identical(other.showPaymentSheet, showPaymentSheet) || other.showPaymentSheet == showPaymentSheet)&&(identical(other.checkoutChange, checkoutChange) || other.checkoutChange == checkoutChange)&&(identical(other.pendingClientId, pendingClientId) || other.pendingClientId == pendingClientId));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(orders),activeOrderId,nextOrderId,isProcessing,checkoutError,checkoutInvoiceId,navigateToClientPicker,f1Required,showPaymentSheet,checkoutChange,pendingClientId);

@override
String toString() {
  return 'CartState(orders: $orders, activeOrderId: $activeOrderId, nextOrderId: $nextOrderId, isProcessing: $isProcessing, checkoutError: $checkoutError, checkoutInvoiceId: $checkoutInvoiceId, navigateToClientPicker: $navigateToClientPicker, f1Required: $f1Required, showPaymentSheet: $showPaymentSheet, checkoutChange: $checkoutChange, pendingClientId: $pendingClientId)';
}


}

/// @nodoc
abstract mixin class $CartStateCopyWith<$Res>  {
  factory $CartStateCopyWith(CartState value, $Res Function(CartState) _then) = _$CartStateCopyWithImpl;
@useResult
$Res call({
 Map<int, List<CartItem>> orders, int activeOrderId, int nextOrderId, bool isProcessing, String? checkoutError, String? checkoutInvoiceId, bool navigateToClientPicker, bool f1Required, bool showPaymentSheet, double checkoutChange, String? pendingClientId
});




}
/// @nodoc
class _$CartStateCopyWithImpl<$Res>
    implements $CartStateCopyWith<$Res> {
  _$CartStateCopyWithImpl(this._self, this._then);

  final CartState _self;
  final $Res Function(CartState) _then;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orders = null,Object? activeOrderId = null,Object? nextOrderId = null,Object? isProcessing = null,Object? checkoutError = freezed,Object? checkoutInvoiceId = freezed,Object? navigateToClientPicker = null,Object? f1Required = null,Object? showPaymentSheet = null,Object? checkoutChange = null,Object? pendingClientId = freezed,}) {
  return _then(_self.copyWith(
orders: null == orders ? _self.orders : orders // ignore: cast_nullable_to_non_nullable
as Map<int, List<CartItem>>,activeOrderId: null == activeOrderId ? _self.activeOrderId : activeOrderId // ignore: cast_nullable_to_non_nullable
as int,nextOrderId: null == nextOrderId ? _self.nextOrderId : nextOrderId // ignore: cast_nullable_to_non_nullable
as int,isProcessing: null == isProcessing ? _self.isProcessing : isProcessing // ignore: cast_nullable_to_non_nullable
as bool,checkoutError: freezed == checkoutError ? _self.checkoutError : checkoutError // ignore: cast_nullable_to_non_nullable
as String?,checkoutInvoiceId: freezed == checkoutInvoiceId ? _self.checkoutInvoiceId : checkoutInvoiceId // ignore: cast_nullable_to_non_nullable
as String?,navigateToClientPicker: null == navigateToClientPicker ? _self.navigateToClientPicker : navigateToClientPicker // ignore: cast_nullable_to_non_nullable
as bool,f1Required: null == f1Required ? _self.f1Required : f1Required // ignore: cast_nullable_to_non_nullable
as bool,showPaymentSheet: null == showPaymentSheet ? _self.showPaymentSheet : showPaymentSheet // ignore: cast_nullable_to_non_nullable
as bool,checkoutChange: null == checkoutChange ? _self.checkoutChange : checkoutChange // ignore: cast_nullable_to_non_nullable
as double,pendingClientId: freezed == pendingClientId ? _self.pendingClientId : pendingClientId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CartState].
extension CartStatePatterns on CartState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CartState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CartState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CartState value)  $default,){
final _that = this;
switch (_that) {
case _CartState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CartState value)?  $default,){
final _that = this;
switch (_that) {
case _CartState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<int, List<CartItem>> orders,  int activeOrderId,  int nextOrderId,  bool isProcessing,  String? checkoutError,  String? checkoutInvoiceId,  bool navigateToClientPicker,  bool f1Required,  bool showPaymentSheet,  double checkoutChange,  String? pendingClientId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CartState() when $default != null:
return $default(_that.orders,_that.activeOrderId,_that.nextOrderId,_that.isProcessing,_that.checkoutError,_that.checkoutInvoiceId,_that.navigateToClientPicker,_that.f1Required,_that.showPaymentSheet,_that.checkoutChange,_that.pendingClientId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<int, List<CartItem>> orders,  int activeOrderId,  int nextOrderId,  bool isProcessing,  String? checkoutError,  String? checkoutInvoiceId,  bool navigateToClientPicker,  bool f1Required,  bool showPaymentSheet,  double checkoutChange,  String? pendingClientId)  $default,) {final _that = this;
switch (_that) {
case _CartState():
return $default(_that.orders,_that.activeOrderId,_that.nextOrderId,_that.isProcessing,_that.checkoutError,_that.checkoutInvoiceId,_that.navigateToClientPicker,_that.f1Required,_that.showPaymentSheet,_that.checkoutChange,_that.pendingClientId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<int, List<CartItem>> orders,  int activeOrderId,  int nextOrderId,  bool isProcessing,  String? checkoutError,  String? checkoutInvoiceId,  bool navigateToClientPicker,  bool f1Required,  bool showPaymentSheet,  double checkoutChange,  String? pendingClientId)?  $default,) {final _that = this;
switch (_that) {
case _CartState() when $default != null:
return $default(_that.orders,_that.activeOrderId,_that.nextOrderId,_that.isProcessing,_that.checkoutError,_that.checkoutInvoiceId,_that.navigateToClientPicker,_that.f1Required,_that.showPaymentSheet,_that.checkoutChange,_that.pendingClientId);case _:
  return null;

}
}

}

/// @nodoc


class _CartState extends CartState {
  const _CartState({final  Map<int, List<CartItem>> orders = const {1 : <CartItem>[]}, this.activeOrderId = 1, this.nextOrderId = 2, this.isProcessing = false, this.checkoutError, this.checkoutInvoiceId, this.navigateToClientPicker = false, this.f1Required = false, this.showPaymentSheet = false, this.checkoutChange = 0.0, this.pendingClientId}): _orders = orders,super._();
  

/// All pending orders keyed by order number.
 final  Map<int, List<CartItem>> _orders;
/// All pending orders keyed by order number.
@override@JsonKey() Map<int, List<CartItem>> get orders {
  if (_orders is EqualUnmodifiableMapView) return _orders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_orders);
}

/// Currently active order number.
@override@JsonKey() final  int activeOrderId;
/// Next order number to assign.
@override@JsonKey() final  int nextOrderId;
@override@JsonKey() final  bool isProcessing;
@override final  String? checkoutError;
@override final  String? checkoutInvoiceId;
/// When true, the UI should navigate to the client picker.
@override@JsonKey() final  bool navigateToClientPicker;
/// When true, checkout was blocked because F1 is required (> 3,000€).
@override@JsonKey() final  bool f1Required;
/// When true, the UI should show the payment bottom sheet.
@override@JsonKey() final  bool showPaymentSheet;
/// Change amount from the last successful checkout.
@override@JsonKey() final  double checkoutChange;
/// Client ID stored while waiting for payment confirmation (F1 flow).
@override final  String? pendingClientId;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CartStateCopyWith<_CartState> get copyWith => __$CartStateCopyWithImpl<_CartState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CartState&&const DeepCollectionEquality().equals(other._orders, _orders)&&(identical(other.activeOrderId, activeOrderId) || other.activeOrderId == activeOrderId)&&(identical(other.nextOrderId, nextOrderId) || other.nextOrderId == nextOrderId)&&(identical(other.isProcessing, isProcessing) || other.isProcessing == isProcessing)&&(identical(other.checkoutError, checkoutError) || other.checkoutError == checkoutError)&&(identical(other.checkoutInvoiceId, checkoutInvoiceId) || other.checkoutInvoiceId == checkoutInvoiceId)&&(identical(other.navigateToClientPicker, navigateToClientPicker) || other.navigateToClientPicker == navigateToClientPicker)&&(identical(other.f1Required, f1Required) || other.f1Required == f1Required)&&(identical(other.showPaymentSheet, showPaymentSheet) || other.showPaymentSheet == showPaymentSheet)&&(identical(other.checkoutChange, checkoutChange) || other.checkoutChange == checkoutChange)&&(identical(other.pendingClientId, pendingClientId) || other.pendingClientId == pendingClientId));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_orders),activeOrderId,nextOrderId,isProcessing,checkoutError,checkoutInvoiceId,navigateToClientPicker,f1Required,showPaymentSheet,checkoutChange,pendingClientId);

@override
String toString() {
  return 'CartState(orders: $orders, activeOrderId: $activeOrderId, nextOrderId: $nextOrderId, isProcessing: $isProcessing, checkoutError: $checkoutError, checkoutInvoiceId: $checkoutInvoiceId, navigateToClientPicker: $navigateToClientPicker, f1Required: $f1Required, showPaymentSheet: $showPaymentSheet, checkoutChange: $checkoutChange, pendingClientId: $pendingClientId)';
}


}

/// @nodoc
abstract mixin class _$CartStateCopyWith<$Res> implements $CartStateCopyWith<$Res> {
  factory _$CartStateCopyWith(_CartState value, $Res Function(_CartState) _then) = __$CartStateCopyWithImpl;
@override @useResult
$Res call({
 Map<int, List<CartItem>> orders, int activeOrderId, int nextOrderId, bool isProcessing, String? checkoutError, String? checkoutInvoiceId, bool navigateToClientPicker, bool f1Required, bool showPaymentSheet, double checkoutChange, String? pendingClientId
});




}
/// @nodoc
class __$CartStateCopyWithImpl<$Res>
    implements _$CartStateCopyWith<$Res> {
  __$CartStateCopyWithImpl(this._self, this._then);

  final _CartState _self;
  final $Res Function(_CartState) _then;

/// Create a copy of CartState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orders = null,Object? activeOrderId = null,Object? nextOrderId = null,Object? isProcessing = null,Object? checkoutError = freezed,Object? checkoutInvoiceId = freezed,Object? navigateToClientPicker = null,Object? f1Required = null,Object? showPaymentSheet = null,Object? checkoutChange = null,Object? pendingClientId = freezed,}) {
  return _then(_CartState(
orders: null == orders ? _self._orders : orders // ignore: cast_nullable_to_non_nullable
as Map<int, List<CartItem>>,activeOrderId: null == activeOrderId ? _self.activeOrderId : activeOrderId // ignore: cast_nullable_to_non_nullable
as int,nextOrderId: null == nextOrderId ? _self.nextOrderId : nextOrderId // ignore: cast_nullable_to_non_nullable
as int,isProcessing: null == isProcessing ? _self.isProcessing : isProcessing // ignore: cast_nullable_to_non_nullable
as bool,checkoutError: freezed == checkoutError ? _self.checkoutError : checkoutError // ignore: cast_nullable_to_non_nullable
as String?,checkoutInvoiceId: freezed == checkoutInvoiceId ? _self.checkoutInvoiceId : checkoutInvoiceId // ignore: cast_nullable_to_non_nullable
as String?,navigateToClientPicker: null == navigateToClientPicker ? _self.navigateToClientPicker : navigateToClientPicker // ignore: cast_nullable_to_non_nullable
as bool,f1Required: null == f1Required ? _self.f1Required : f1Required // ignore: cast_nullable_to_non_nullable
as bool,showPaymentSheet: null == showPaymentSheet ? _self.showPaymentSheet : showPaymentSheet // ignore: cast_nullable_to_non_nullable
as bool,checkoutChange: null == checkoutChange ? _self.checkoutChange : checkoutChange // ignore: cast_nullable_to_non_nullable
as double,pendingClientId: freezed == pendingClientId ? _self.pendingClientId : pendingClientId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
