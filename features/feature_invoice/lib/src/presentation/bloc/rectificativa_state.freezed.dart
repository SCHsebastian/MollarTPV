// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rectificativa_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RectificativaState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RectificativaState()';
}


}

/// @nodoc
class $RectificativaStateCopyWith<$Res>  {
$RectificativaStateCopyWith(RectificativaState _, $Res Function(RectificativaState) __);
}


/// Adds pattern-matching-related methods to [RectificativaState].
extension RectificativaStatePatterns on RectificativaState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RectificativaLoading value)?  loading,TResult Function( RectificativaChooseMethod value)?  chooseMethod,TResult Function( RectificativaEditItems value)?  editItems,TResult Function( RectificativaEnterAdjustment value)?  enterAdjustment,TResult Function( RectificativaConfirm value)?  confirm,TResult Function( RectificativaProcessing value)?  processing,TResult Function( RectificativaSuccess value)?  success,TResult Function( RectificativaError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RectificativaLoading() when loading != null:
return loading(_that);case RectificativaChooseMethod() when chooseMethod != null:
return chooseMethod(_that);case RectificativaEditItems() when editItems != null:
return editItems(_that);case RectificativaEnterAdjustment() when enterAdjustment != null:
return enterAdjustment(_that);case RectificativaConfirm() when confirm != null:
return confirm(_that);case RectificativaProcessing() when processing != null:
return processing(_that);case RectificativaSuccess() when success != null:
return success(_that);case RectificativaError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RectificativaLoading value)  loading,required TResult Function( RectificativaChooseMethod value)  chooseMethod,required TResult Function( RectificativaEditItems value)  editItems,required TResult Function( RectificativaEnterAdjustment value)  enterAdjustment,required TResult Function( RectificativaConfirm value)  confirm,required TResult Function( RectificativaProcessing value)  processing,required TResult Function( RectificativaSuccess value)  success,required TResult Function( RectificativaError value)  error,}){
final _that = this;
switch (_that) {
case RectificativaLoading():
return loading(_that);case RectificativaChooseMethod():
return chooseMethod(_that);case RectificativaEditItems():
return editItems(_that);case RectificativaEnterAdjustment():
return enterAdjustment(_that);case RectificativaConfirm():
return confirm(_that);case RectificativaProcessing():
return processing(_that);case RectificativaSuccess():
return success(_that);case RectificativaError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RectificativaLoading value)?  loading,TResult? Function( RectificativaChooseMethod value)?  chooseMethod,TResult? Function( RectificativaEditItems value)?  editItems,TResult? Function( RectificativaEnterAdjustment value)?  enterAdjustment,TResult? Function( RectificativaConfirm value)?  confirm,TResult? Function( RectificativaProcessing value)?  processing,TResult? Function( RectificativaSuccess value)?  success,TResult? Function( RectificativaError value)?  error,}){
final _that = this;
switch (_that) {
case RectificativaLoading() when loading != null:
return loading(_that);case RectificativaChooseMethod() when chooseMethod != null:
return chooseMethod(_that);case RectificativaEditItems() when editItems != null:
return editItems(_that);case RectificativaEnterAdjustment() when enterAdjustment != null:
return enterAdjustment(_that);case RectificativaConfirm() when confirm != null:
return confirm(_that);case RectificativaProcessing() when processing != null:
return processing(_that);case RectificativaSuccess() when success != null:
return success(_that);case RectificativaError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( Invoice original)?  chooseMethod,TResult Function( Invoice original,  CorrectionMethod method,  List<InvoiceLineItem> lineItems)?  editItems,TResult Function( Invoice original,  CorrectionMethod method,  String description,  double amount,  IvaType ivaType)?  enterAdjustment,TResult Function( Invoice original,  CorrectionMethod method,  List<InvoiceLineItem> lineItems,  InvoiceType rectificativaType,  String seriesPrefix,  double totalAmount)?  confirm,TResult Function()?  processing,TResult Function( Invoice rectificativa)?  success,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RectificativaLoading() when loading != null:
return loading();case RectificativaChooseMethod() when chooseMethod != null:
return chooseMethod(_that.original);case RectificativaEditItems() when editItems != null:
return editItems(_that.original,_that.method,_that.lineItems);case RectificativaEnterAdjustment() when enterAdjustment != null:
return enterAdjustment(_that.original,_that.method,_that.description,_that.amount,_that.ivaType);case RectificativaConfirm() when confirm != null:
return confirm(_that.original,_that.method,_that.lineItems,_that.rectificativaType,_that.seriesPrefix,_that.totalAmount);case RectificativaProcessing() when processing != null:
return processing();case RectificativaSuccess() when success != null:
return success(_that.rectificativa);case RectificativaError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( Invoice original)  chooseMethod,required TResult Function( Invoice original,  CorrectionMethod method,  List<InvoiceLineItem> lineItems)  editItems,required TResult Function( Invoice original,  CorrectionMethod method,  String description,  double amount,  IvaType ivaType)  enterAdjustment,required TResult Function( Invoice original,  CorrectionMethod method,  List<InvoiceLineItem> lineItems,  InvoiceType rectificativaType,  String seriesPrefix,  double totalAmount)  confirm,required TResult Function()  processing,required TResult Function( Invoice rectificativa)  success,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case RectificativaLoading():
return loading();case RectificativaChooseMethod():
return chooseMethod(_that.original);case RectificativaEditItems():
return editItems(_that.original,_that.method,_that.lineItems);case RectificativaEnterAdjustment():
return enterAdjustment(_that.original,_that.method,_that.description,_that.amount,_that.ivaType);case RectificativaConfirm():
return confirm(_that.original,_that.method,_that.lineItems,_that.rectificativaType,_that.seriesPrefix,_that.totalAmount);case RectificativaProcessing():
return processing();case RectificativaSuccess():
return success(_that.rectificativa);case RectificativaError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( Invoice original)?  chooseMethod,TResult? Function( Invoice original,  CorrectionMethod method,  List<InvoiceLineItem> lineItems)?  editItems,TResult? Function( Invoice original,  CorrectionMethod method,  String description,  double amount,  IvaType ivaType)?  enterAdjustment,TResult? Function( Invoice original,  CorrectionMethod method,  List<InvoiceLineItem> lineItems,  InvoiceType rectificativaType,  String seriesPrefix,  double totalAmount)?  confirm,TResult? Function()?  processing,TResult? Function( Invoice rectificativa)?  success,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case RectificativaLoading() when loading != null:
return loading();case RectificativaChooseMethod() when chooseMethod != null:
return chooseMethod(_that.original);case RectificativaEditItems() when editItems != null:
return editItems(_that.original,_that.method,_that.lineItems);case RectificativaEnterAdjustment() when enterAdjustment != null:
return enterAdjustment(_that.original,_that.method,_that.description,_that.amount,_that.ivaType);case RectificativaConfirm() when confirm != null:
return confirm(_that.original,_that.method,_that.lineItems,_that.rectificativaType,_that.seriesPrefix,_that.totalAmount);case RectificativaProcessing() when processing != null:
return processing();case RectificativaSuccess() when success != null:
return success(_that.rectificativa);case RectificativaError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class RectificativaLoading implements RectificativaState {
  const RectificativaLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RectificativaState.loading()';
}


}




/// @nodoc


class RectificativaChooseMethod implements RectificativaState {
  const RectificativaChooseMethod({required this.original});
  

 final  Invoice original;

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificativaChooseMethodCopyWith<RectificativaChooseMethod> get copyWith => _$RectificativaChooseMethodCopyWithImpl<RectificativaChooseMethod>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaChooseMethod&&(identical(other.original, original) || other.original == original));
}


@override
int get hashCode => Object.hash(runtimeType,original);

@override
String toString() {
  return 'RectificativaState.chooseMethod(original: $original)';
}


}

/// @nodoc
abstract mixin class $RectificativaChooseMethodCopyWith<$Res> implements $RectificativaStateCopyWith<$Res> {
  factory $RectificativaChooseMethodCopyWith(RectificativaChooseMethod value, $Res Function(RectificativaChooseMethod) _then) = _$RectificativaChooseMethodCopyWithImpl;
@useResult
$Res call({
 Invoice original
});


$InvoiceCopyWith<$Res> get original;

}
/// @nodoc
class _$RectificativaChooseMethodCopyWithImpl<$Res>
    implements $RectificativaChooseMethodCopyWith<$Res> {
  _$RectificativaChooseMethodCopyWithImpl(this._self, this._then);

  final RectificativaChooseMethod _self;
  final $Res Function(RectificativaChooseMethod) _then;

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? original = null,}) {
  return _then(RectificativaChooseMethod(
original: null == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Invoice,
  ));
}

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceCopyWith<$Res> get original {
  
  return $InvoiceCopyWith<$Res>(_self.original, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}

/// @nodoc


class RectificativaEditItems implements RectificativaState {
  const RectificativaEditItems({required this.original, required this.method, required final  List<InvoiceLineItem> lineItems}): _lineItems = lineItems;
  

 final  Invoice original;
 final  CorrectionMethod method;
 final  List<InvoiceLineItem> _lineItems;
 List<InvoiceLineItem> get lineItems {
  if (_lineItems is EqualUnmodifiableListView) return _lineItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lineItems);
}


/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificativaEditItemsCopyWith<RectificativaEditItems> get copyWith => _$RectificativaEditItemsCopyWithImpl<RectificativaEditItems>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaEditItems&&(identical(other.original, original) || other.original == original)&&(identical(other.method, method) || other.method == method)&&const DeepCollectionEquality().equals(other._lineItems, _lineItems));
}


@override
int get hashCode => Object.hash(runtimeType,original,method,const DeepCollectionEquality().hash(_lineItems));

@override
String toString() {
  return 'RectificativaState.editItems(original: $original, method: $method, lineItems: $lineItems)';
}


}

/// @nodoc
abstract mixin class $RectificativaEditItemsCopyWith<$Res> implements $RectificativaStateCopyWith<$Res> {
  factory $RectificativaEditItemsCopyWith(RectificativaEditItems value, $Res Function(RectificativaEditItems) _then) = _$RectificativaEditItemsCopyWithImpl;
@useResult
$Res call({
 Invoice original, CorrectionMethod method, List<InvoiceLineItem> lineItems
});


$InvoiceCopyWith<$Res> get original;

}
/// @nodoc
class _$RectificativaEditItemsCopyWithImpl<$Res>
    implements $RectificativaEditItemsCopyWith<$Res> {
  _$RectificativaEditItemsCopyWithImpl(this._self, this._then);

  final RectificativaEditItems _self;
  final $Res Function(RectificativaEditItems) _then;

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? original = null,Object? method = null,Object? lineItems = null,}) {
  return _then(RectificativaEditItems(
original: null == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Invoice,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as CorrectionMethod,lineItems: null == lineItems ? _self._lineItems : lineItems // ignore: cast_nullable_to_non_nullable
as List<InvoiceLineItem>,
  ));
}

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceCopyWith<$Res> get original {
  
  return $InvoiceCopyWith<$Res>(_self.original, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}

/// @nodoc


class RectificativaEnterAdjustment implements RectificativaState {
  const RectificativaEnterAdjustment({required this.original, required this.method, this.description = '', this.amount = 0.0, this.ivaType = IvaType.general});
  

 final  Invoice original;
 final  CorrectionMethod method;
@JsonKey() final  String description;
@JsonKey() final  double amount;
@JsonKey() final  IvaType ivaType;

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificativaEnterAdjustmentCopyWith<RectificativaEnterAdjustment> get copyWith => _$RectificativaEnterAdjustmentCopyWithImpl<RectificativaEnterAdjustment>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaEnterAdjustment&&(identical(other.original, original) || other.original == original)&&(identical(other.method, method) || other.method == method)&&(identical(other.description, description) || other.description == description)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.ivaType, ivaType) || other.ivaType == ivaType));
}


@override
int get hashCode => Object.hash(runtimeType,original,method,description,amount,ivaType);

@override
String toString() {
  return 'RectificativaState.enterAdjustment(original: $original, method: $method, description: $description, amount: $amount, ivaType: $ivaType)';
}


}

/// @nodoc
abstract mixin class $RectificativaEnterAdjustmentCopyWith<$Res> implements $RectificativaStateCopyWith<$Res> {
  factory $RectificativaEnterAdjustmentCopyWith(RectificativaEnterAdjustment value, $Res Function(RectificativaEnterAdjustment) _then) = _$RectificativaEnterAdjustmentCopyWithImpl;
@useResult
$Res call({
 Invoice original, CorrectionMethod method, String description, double amount, IvaType ivaType
});


$InvoiceCopyWith<$Res> get original;

}
/// @nodoc
class _$RectificativaEnterAdjustmentCopyWithImpl<$Res>
    implements $RectificativaEnterAdjustmentCopyWith<$Res> {
  _$RectificativaEnterAdjustmentCopyWithImpl(this._self, this._then);

  final RectificativaEnterAdjustment _self;
  final $Res Function(RectificativaEnterAdjustment) _then;

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? original = null,Object? method = null,Object? description = null,Object? amount = null,Object? ivaType = null,}) {
  return _then(RectificativaEnterAdjustment(
original: null == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Invoice,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as CorrectionMethod,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,ivaType: null == ivaType ? _self.ivaType : ivaType // ignore: cast_nullable_to_non_nullable
as IvaType,
  ));
}

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceCopyWith<$Res> get original {
  
  return $InvoiceCopyWith<$Res>(_self.original, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}

/// @nodoc


class RectificativaConfirm implements RectificativaState {
  const RectificativaConfirm({required this.original, required this.method, required final  List<InvoiceLineItem> lineItems, required this.rectificativaType, required this.seriesPrefix, required this.totalAmount}): _lineItems = lineItems;
  

 final  Invoice original;
 final  CorrectionMethod method;
 final  List<InvoiceLineItem> _lineItems;
 List<InvoiceLineItem> get lineItems {
  if (_lineItems is EqualUnmodifiableListView) return _lineItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lineItems);
}

 final  InvoiceType rectificativaType;
 final  String seriesPrefix;
 final  double totalAmount;

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificativaConfirmCopyWith<RectificativaConfirm> get copyWith => _$RectificativaConfirmCopyWithImpl<RectificativaConfirm>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaConfirm&&(identical(other.original, original) || other.original == original)&&(identical(other.method, method) || other.method == method)&&const DeepCollectionEquality().equals(other._lineItems, _lineItems)&&(identical(other.rectificativaType, rectificativaType) || other.rectificativaType == rectificativaType)&&(identical(other.seriesPrefix, seriesPrefix) || other.seriesPrefix == seriesPrefix)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount));
}


@override
int get hashCode => Object.hash(runtimeType,original,method,const DeepCollectionEquality().hash(_lineItems),rectificativaType,seriesPrefix,totalAmount);

@override
String toString() {
  return 'RectificativaState.confirm(original: $original, method: $method, lineItems: $lineItems, rectificativaType: $rectificativaType, seriesPrefix: $seriesPrefix, totalAmount: $totalAmount)';
}


}

/// @nodoc
abstract mixin class $RectificativaConfirmCopyWith<$Res> implements $RectificativaStateCopyWith<$Res> {
  factory $RectificativaConfirmCopyWith(RectificativaConfirm value, $Res Function(RectificativaConfirm) _then) = _$RectificativaConfirmCopyWithImpl;
@useResult
$Res call({
 Invoice original, CorrectionMethod method, List<InvoiceLineItem> lineItems, InvoiceType rectificativaType, String seriesPrefix, double totalAmount
});


$InvoiceCopyWith<$Res> get original;

}
/// @nodoc
class _$RectificativaConfirmCopyWithImpl<$Res>
    implements $RectificativaConfirmCopyWith<$Res> {
  _$RectificativaConfirmCopyWithImpl(this._self, this._then);

  final RectificativaConfirm _self;
  final $Res Function(RectificativaConfirm) _then;

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? original = null,Object? method = null,Object? lineItems = null,Object? rectificativaType = null,Object? seriesPrefix = null,Object? totalAmount = null,}) {
  return _then(RectificativaConfirm(
original: null == original ? _self.original : original // ignore: cast_nullable_to_non_nullable
as Invoice,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as CorrectionMethod,lineItems: null == lineItems ? _self._lineItems : lineItems // ignore: cast_nullable_to_non_nullable
as List<InvoiceLineItem>,rectificativaType: null == rectificativaType ? _self.rectificativaType : rectificativaType // ignore: cast_nullable_to_non_nullable
as InvoiceType,seriesPrefix: null == seriesPrefix ? _self.seriesPrefix : seriesPrefix // ignore: cast_nullable_to_non_nullable
as String,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceCopyWith<$Res> get original {
  
  return $InvoiceCopyWith<$Res>(_self.original, (value) {
    return _then(_self.copyWith(original: value));
  });
}
}

/// @nodoc


class RectificativaProcessing implements RectificativaState {
  const RectificativaProcessing();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaProcessing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'RectificativaState.processing()';
}


}




/// @nodoc


class RectificativaSuccess implements RectificativaState {
  const RectificativaSuccess({required this.rectificativa});
  

 final  Invoice rectificativa;

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificativaSuccessCopyWith<RectificativaSuccess> get copyWith => _$RectificativaSuccessCopyWithImpl<RectificativaSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaSuccess&&(identical(other.rectificativa, rectificativa) || other.rectificativa == rectificativa));
}


@override
int get hashCode => Object.hash(runtimeType,rectificativa);

@override
String toString() {
  return 'RectificativaState.success(rectificativa: $rectificativa)';
}


}

/// @nodoc
abstract mixin class $RectificativaSuccessCopyWith<$Res> implements $RectificativaStateCopyWith<$Res> {
  factory $RectificativaSuccessCopyWith(RectificativaSuccess value, $Res Function(RectificativaSuccess) _then) = _$RectificativaSuccessCopyWithImpl;
@useResult
$Res call({
 Invoice rectificativa
});


$InvoiceCopyWith<$Res> get rectificativa;

}
/// @nodoc
class _$RectificativaSuccessCopyWithImpl<$Res>
    implements $RectificativaSuccessCopyWith<$Res> {
  _$RectificativaSuccessCopyWithImpl(this._self, this._then);

  final RectificativaSuccess _self;
  final $Res Function(RectificativaSuccess) _then;

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? rectificativa = null,}) {
  return _then(RectificativaSuccess(
rectificativa: null == rectificativa ? _self.rectificativa : rectificativa // ignore: cast_nullable_to_non_nullable
as Invoice,
  ));
}

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceCopyWith<$Res> get rectificativa {
  
  return $InvoiceCopyWith<$Res>(_self.rectificativa, (value) {
    return _then(_self.copyWith(rectificativa: value));
  });
}
}

/// @nodoc


class RectificativaError implements RectificativaState {
  const RectificativaError(this.message);
  

 final  String message;

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RectificativaErrorCopyWith<RectificativaError> get copyWith => _$RectificativaErrorCopyWithImpl<RectificativaError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RectificativaError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'RectificativaState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $RectificativaErrorCopyWith<$Res> implements $RectificativaStateCopyWith<$Res> {
  factory $RectificativaErrorCopyWith(RectificativaError value, $Res Function(RectificativaError) _then) = _$RectificativaErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$RectificativaErrorCopyWithImpl<$Res>
    implements $RectificativaErrorCopyWith<$Res> {
  _$RectificativaErrorCopyWithImpl(this._self, this._then);

  final RectificativaError _self;
  final $Res Function(RectificativaError) _then;

/// Create a copy of RectificativaState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(RectificativaError(
null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
