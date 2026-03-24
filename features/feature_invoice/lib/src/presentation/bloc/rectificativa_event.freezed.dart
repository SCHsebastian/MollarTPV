// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectificativa_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RectificativaEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RectificativaEvent()';
}


}

/// @nodoc
class $RectificativaEventCopyWith<$Res>  {
$RectificativaEventCopyWith(RectificativaEvent _, $Res Function(RectificativaEvent) __);
}


/// Adds pattern-matching-related methods to [RectificativaEvent].
extension RectificativaEventPatterns on RectificativaEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RectificativaLoadOriginal value)?  loadOriginal,TResult Function( RectificativaMethodChosen value)?  methodChosen,TResult Function( RectificativaLineItemsUpdated value)?  lineItemsUpdated,TResult Function( RectificativaAdjustmentUpdated value)?  adjustmentUpdated,TResult Function( RectificativaProceedToConfirm value)?  proceedToConfirm,TResult Function( RectificativaConfirmed value)?  confirmed,TResult Function( RectificativaBackPressed value)?  backPressed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RectificativaLoadOriginal() when loadOriginal != null:
return loadOriginal(_that);case RectificativaMethodChosen() when methodChosen != null:
return methodChosen(_that);case RectificativaLineItemsUpdated() when lineItemsUpdated != null:
return lineItemsUpdated(_that);case RectificativaAdjustmentUpdated() when adjustmentUpdated != null:
return adjustmentUpdated(_that);case RectificativaProceedToConfirm() when proceedToConfirm != null:
return proceedToConfirm(_that);case RectificativaConfirmed() when confirmed != null:
return confirmed(_that);case RectificativaBackPressed() when backPressed != null:
return backPressed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RectificativaLoadOriginal value)  loadOriginal,required TResult Function( RectificativaMethodChosen value)  methodChosen,required TResult Function( RectificativaLineItemsUpdated value)  lineItemsUpdated,required TResult Function( RectificativaAdjustmentUpdated value)  adjustmentUpdated,required TResult Function( RectificativaProceedToConfirm value)  proceedToConfirm,required TResult Function( RectificativaConfirmed value)  confirmed,required TResult Function( RectificativaBackPressed value)  backPressed,}){
final _that = this;
switch (_that) {
case RectificativaLoadOriginal():
return loadOriginal(_that);case RectificativaMethodChosen():
return methodChosen(_that);case RectificativaLineItemsUpdated():
return lineItemsUpdated(_that);case RectificativaAdjustmentUpdated():
return adjustmentUpdated(_that);case RectificativaProceedToConfirm():
return proceedToConfirm(_that);case RectificativaConfirmed():
return confirmed(_that);case RectificativaBackPressed():
return backPressed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RectificativaLoadOriginal value)?  loadOriginal,TResult? Function( RectificativaMethodChosen value)?  methodChosen,TResult? Function( RectificativaLineItemsUpdated value)?  lineItemsUpdated,TResult? Function( RectificativaAdjustmentUpdated value)?  adjustmentUpdated,TResult? Function( RectificativaProceedToConfirm value)?  proceedToConfirm,TResult? Function( RectificativaConfirmed value)?  confirmed,TResult? Function( RectificativaBackPressed value)?  backPressed,}){
final _that = this;
switch (_that) {
case RectificativaLoadOriginal() when loadOriginal != null:
return loadOriginal(_that);case RectificativaMethodChosen() when methodChosen != null:
return methodChosen(_that);case RectificativaLineItemsUpdated() when lineItemsUpdated != null:
return lineItemsUpdated(_that);case RectificativaAdjustmentUpdated() when adjustmentUpdated != null:
return adjustmentUpdated(_that);case RectificativaProceedToConfirm() when proceedToConfirm != null:
return proceedToConfirm(_that);case RectificativaConfirmed() when confirmed != null:
return confirmed(_that);case RectificativaBackPressed() when backPressed != null:
return backPressed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String invoiceId)?  loadOriginal,TResult Function( CorrectionMethod method)?  methodChosen,TResult Function( List<InvoiceLineItem> items)?  lineItemsUpdated,TResult Function( String description,  double amount,  IvaType ivaType)?  adjustmentUpdated,TResult Function()?  proceedToConfirm,TResult Function( List<PaymentEntry> payments)?  confirmed,TResult Function()?  backPressed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RectificativaLoadOriginal() when loadOriginal != null:
return loadOriginal(_that.invoiceId);case RectificativaMethodChosen() when methodChosen != null:
return methodChosen(_that.method);case RectificativaLineItemsUpdated() when lineItemsUpdated != null:
return lineItemsUpdated(_that.items);case RectificativaAdjustmentUpdated() when adjustmentUpdated != null:
return adjustmentUpdated(_that.description,_that.amount,_that.ivaType);case RectificativaProceedToConfirm() when proceedToConfirm != null:
return proceedToConfirm();case RectificativaConfirmed() when confirmed != null:
return confirmed(_that.payments);case RectificativaBackPressed() when backPressed != null:
return backPressed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String invoiceId)  loadOriginal,required TResult Function( CorrectionMethod method)  methodChosen,required TResult Function( List<InvoiceLineItem> items)  lineItemsUpdated,required TResult Function( String description,  double amount,  IvaType ivaType)  adjustmentUpdated,required TResult Function()  proceedToConfirm,required TResult Function( List<PaymentEntry> payments)  confirmed,required TResult Function()  backPressed,}) {final _that = this;
switch (_that) {
case RectificativaLoadOriginal():
return loadOriginal(_that.invoiceId);case RectificativaMethodChosen():
return methodChosen(_that.method);case RectificativaLineItemsUpdated():
return lineItemsUpdated(_that.items);case RectificativaAdjustmentUpdated():
return adjustmentUpdated(_that.description,_that.amount,_that.ivaType);case RectificativaProceedToConfirm():
return proceedToConfirm();case RectificativaConfirmed():
return confirmed(_that.payments);case RectificativaBackPressed():
return backPressed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String invoiceId)?  loadOriginal,TResult? Function( CorrectionMethod method)?  methodChosen,TResult? Function( List<InvoiceLineItem> items)?  lineItemsUpdated,TResult? Function( String description,  double amount,  IvaType ivaType)?  adjustmentUpdated,TResult? Function()?  proceedToConfirm,TResult? Function( List<PaymentEntry> payments)?  confirmed,TResult? Function()?  backPressed,}) {final _that = this;
switch (_that) {
case RectificativaLoadOriginal() when loadOriginal != null:
return loadOriginal(_that.invoiceId);case RectificativaMethodChosen() when methodChosen != null:
return methodChosen(_that.method);case RectificativaLineItemsUpdated() when lineItemsUpdated != null:
return lineItemsUpdated(_that.items);case RectificativaAdjustmentUpdated() when adjustmentUpdated != null:
return adjustmentUpdated(_that.description,_that.amount,_that.ivaType);case RectificativaProceedToConfirm() when proceedToConfirm != null:
return proceedToConfirm();case RectificativaConfirmed() when confirmed != null:
return confirmed(_that.payments);case RectificativaBackPressed() when backPressed != null:
return backPressed();case _:
  return null;

}
}

}

/// @nodoc


class RectificativaLoadOriginal implements RectificativaEvent {
  const RectificativaLoadOriginal(this.invoiceId);
  

 final  String invoiceId;

/// Create a copy of RectificativaEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificativaLoadOriginalCopyWith<RectificativaLoadOriginal> get copyWith => _$RectificativaLoadOriginalCopyWithImpl<RectificativaLoadOriginal>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaLoadOriginal&&(identical(other.invoiceId, invoiceId) || other.invoiceId == invoiceId));
}


@override
int get hashCode => Object.hash(runtimeType,invoiceId);

@override
String toString() {
  return 'RectificativaEvent.loadOriginal(invoiceId: $invoiceId)';
}


}

/// @nodoc
abstract mixin class $RectificativaLoadOriginalCopyWith<$Res> implements $RectificativaEventCopyWith<$Res> {
  factory $RectificativaLoadOriginalCopyWith(RectificativaLoadOriginal value, $Res Function(RectificativaLoadOriginal) _then) = _$RectificativaLoadOriginalCopyWithImpl;
@useResult
$Res call({
 String invoiceId
});




}
/// @nodoc
class _$RectificativaLoadOriginalCopyWithImpl<$Res>
    implements $RectificativaLoadOriginalCopyWith<$Res> {
  _$RectificativaLoadOriginalCopyWithImpl(this._self, this._then);

  final RectificativaLoadOriginal _self;
  final $Res Function(RectificativaLoadOriginal) _then;

/// Create a copy of RectificativaEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? invoiceId = null,}) {
  return _then(RectificativaLoadOriginal(
null == invoiceId ? _self.invoiceId : invoiceId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class RectificativaMethodChosen implements RectificativaEvent {
  const RectificativaMethodChosen(this.method);
  

 final  CorrectionMethod method;

/// Create a copy of RectificativaEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificativaMethodChosenCopyWith<RectificativaMethodChosen> get copyWith => _$RectificativaMethodChosenCopyWithImpl<RectificativaMethodChosen>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaMethodChosen&&(identical(other.method, method) || other.method == method));
}


@override
int get hashCode => Object.hash(runtimeType,method);

@override
String toString() {
  return 'RectificativaEvent.methodChosen(method: $method)';
}


}

/// @nodoc
abstract mixin class $RectificativaMethodChosenCopyWith<$Res> implements $RectificativaEventCopyWith<$Res> {
  factory $RectificativaMethodChosenCopyWith(RectificativaMethodChosen value, $Res Function(RectificativaMethodChosen) _then) = _$RectificativaMethodChosenCopyWithImpl;
@useResult
$Res call({
 CorrectionMethod method
});




}
/// @nodoc
class _$RectificativaMethodChosenCopyWithImpl<$Res>
    implements $RectificativaMethodChosenCopyWith<$Res> {
  _$RectificativaMethodChosenCopyWithImpl(this._self, this._then);

  final RectificativaMethodChosen _self;
  final $Res Function(RectificativaMethodChosen) _then;

/// Create a copy of RectificativaEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? method = null,}) {
  return _then(RectificativaMethodChosen(
null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as CorrectionMethod,
  ));
}


}

/// @nodoc


class RectificativaLineItemsUpdated implements RectificativaEvent {
  const RectificativaLineItemsUpdated(final  List<InvoiceLineItem> items): _items = items;
  

 final  List<InvoiceLineItem> _items;
 List<InvoiceLineItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}


/// Create a copy of RectificativaEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificativaLineItemsUpdatedCopyWith<RectificativaLineItemsUpdated> get copyWith => _$RectificativaLineItemsUpdatedCopyWithImpl<RectificativaLineItemsUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaLineItemsUpdated&&const DeepCollectionEquality().equals(other._items, _items));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items));

@override
String toString() {
  return 'RectificativaEvent.lineItemsUpdated(items: $items)';
}


}

/// @nodoc
abstract mixin class $RectificativaLineItemsUpdatedCopyWith<$Res> implements $RectificativaEventCopyWith<$Res> {
  factory $RectificativaLineItemsUpdatedCopyWith(RectificativaLineItemsUpdated value, $Res Function(RectificativaLineItemsUpdated) _then) = _$RectificativaLineItemsUpdatedCopyWithImpl;
@useResult
$Res call({
 List<InvoiceLineItem> items
});




}
/// @nodoc
class _$RectificativaLineItemsUpdatedCopyWithImpl<$Res>
    implements $RectificativaLineItemsUpdatedCopyWith<$Res> {
  _$RectificativaLineItemsUpdatedCopyWithImpl(this._self, this._then);

  final RectificativaLineItemsUpdated _self;
  final $Res Function(RectificativaLineItemsUpdated) _then;

/// Create a copy of RectificativaEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,}) {
  return _then(RectificativaLineItemsUpdated(
null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<InvoiceLineItem>,
  ));
}


}

/// @nodoc


class RectificativaAdjustmentUpdated implements RectificativaEvent {
  const RectificativaAdjustmentUpdated({required this.description, required this.amount, required this.ivaType});
  

 final  String description;
 final  double amount;
 final  IvaType ivaType;

/// Create a copy of RectificativaEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificativaAdjustmentUpdatedCopyWith<RectificativaAdjustmentUpdated> get copyWith => _$RectificativaAdjustmentUpdatedCopyWithImpl<RectificativaAdjustmentUpdated>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaAdjustmentUpdated&&(identical(other.description, description) || other.description == description)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.ivaType, ivaType) || other.ivaType == ivaType));
}


@override
int get hashCode => Object.hash(runtimeType,description,amount,ivaType);

@override
String toString() {
  return 'RectificativaEvent.adjustmentUpdated(description: $description, amount: $amount, ivaType: $ivaType)';
}


}

/// @nodoc
abstract mixin class $RectificativaAdjustmentUpdatedCopyWith<$Res> implements $RectificativaEventCopyWith<$Res> {
  factory $RectificativaAdjustmentUpdatedCopyWith(RectificativaAdjustmentUpdated value, $Res Function(RectificativaAdjustmentUpdated) _then) = _$RectificativaAdjustmentUpdatedCopyWithImpl;
@useResult
$Res call({
 String description, double amount, IvaType ivaType
});




}
/// @nodoc
class _$RectificativaAdjustmentUpdatedCopyWithImpl<$Res>
    implements $RectificativaAdjustmentUpdatedCopyWith<$Res> {
  _$RectificativaAdjustmentUpdatedCopyWithImpl(this._self, this._then);

  final RectificativaAdjustmentUpdated _self;
  final $Res Function(RectificativaAdjustmentUpdated) _then;

/// Create a copy of RectificativaEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? description = null,Object? amount = null,Object? ivaType = null,}) {
  return _then(RectificativaAdjustmentUpdated(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,ivaType: null == ivaType ? _self.ivaType : ivaType // ignore: cast_nullable_to_non_nullable
as IvaType,
  ));
}


}

/// @nodoc


class RectificativaProceedToConfirm implements RectificativaEvent {
  const RectificativaProceedToConfirm();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaProceedToConfirm);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RectificativaEvent.proceedToConfirm()';
}


}




/// @nodoc


class RectificativaConfirmed implements RectificativaEvent {
  const RectificativaConfirmed(final  List<PaymentEntry> payments): _payments = payments;
  

 final  List<PaymentEntry> _payments;
 List<PaymentEntry> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}


/// Create a copy of RectificativaEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificativaConfirmedCopyWith<RectificativaConfirmed> get copyWith => _$RectificativaConfirmedCopyWithImpl<RectificativaConfirmed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaConfirmed&&const DeepCollectionEquality().equals(other._payments, _payments));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_payments));

@override
String toString() {
  return 'RectificativaEvent.confirmed(payments: $payments)';
}


}

/// @nodoc
abstract mixin class $RectificativaConfirmedCopyWith<$Res> implements $RectificativaEventCopyWith<$Res> {
  factory $RectificativaConfirmedCopyWith(RectificativaConfirmed value, $Res Function(RectificativaConfirmed) _then) = _$RectificativaConfirmedCopyWithImpl;
@useResult
$Res call({
 List<PaymentEntry> payments
});




}
/// @nodoc
class _$RectificativaConfirmedCopyWithImpl<$Res>
    implements $RectificativaConfirmedCopyWith<$Res> {
  _$RectificativaConfirmedCopyWithImpl(this._self, this._then);

  final RectificativaConfirmed _self;
  final $Res Function(RectificativaConfirmed) _then;

/// Create a copy of RectificativaEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? payments = null,}) {
  return _then(RectificativaConfirmed(
null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<PaymentEntry>,
  ));
}


}

/// @nodoc


class RectificativaBackPressed implements RectificativaEvent {
  const RectificativaBackPressed();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaBackPressed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RectificativaEvent.backPressed()';
}


}




// dart format on
