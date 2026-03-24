// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invoice_detail_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InvoiceDetailState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceDetailState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceDetailState()';
}


}

/// @nodoc
class $InvoiceDetailStateCopyWith<$Res>  {
$InvoiceDetailStateCopyWith(InvoiceDetailState _, $Res Function(InvoiceDetailState) __);
}


/// Adds pattern-matching-related methods to [InvoiceDetailState].
extension InvoiceDetailStatePatterns on InvoiceDetailState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InvoiceDetailInitial value)?  initial,TResult Function( InvoiceDetailLoading value)?  loading,TResult Function( InvoiceDetailLoaded value)?  loaded,TResult Function( InvoiceDetailActionInProgress value)?  actionInProgress,TResult Function( InvoiceDetailActionSuccess value)?  actionSuccess,TResult Function( InvoiceDetailError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InvoiceDetailInitial() when initial != null:
return initial(_that);case InvoiceDetailLoading() when loading != null:
return loading(_that);case InvoiceDetailLoaded() when loaded != null:
return loaded(_that);case InvoiceDetailActionInProgress() when actionInProgress != null:
return actionInProgress(_that);case InvoiceDetailActionSuccess() when actionSuccess != null:
return actionSuccess(_that);case InvoiceDetailError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InvoiceDetailInitial value)  initial,required TResult Function( InvoiceDetailLoading value)  loading,required TResult Function( InvoiceDetailLoaded value)  loaded,required TResult Function( InvoiceDetailActionInProgress value)  actionInProgress,required TResult Function( InvoiceDetailActionSuccess value)  actionSuccess,required TResult Function( InvoiceDetailError value)  error,}){
final _that = this;
switch (_that) {
case InvoiceDetailInitial():
return initial(_that);case InvoiceDetailLoading():
return loading(_that);case InvoiceDetailLoaded():
return loaded(_that);case InvoiceDetailActionInProgress():
return actionInProgress(_that);case InvoiceDetailActionSuccess():
return actionSuccess(_that);case InvoiceDetailError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InvoiceDetailInitial value)?  initial,TResult? Function( InvoiceDetailLoading value)?  loading,TResult? Function( InvoiceDetailLoaded value)?  loaded,TResult? Function( InvoiceDetailActionInProgress value)?  actionInProgress,TResult? Function( InvoiceDetailActionSuccess value)?  actionSuccess,TResult? Function( InvoiceDetailError value)?  error,}){
final _that = this;
switch (_that) {
case InvoiceDetailInitial() when initial != null:
return initial(_that);case InvoiceDetailLoading() when loading != null:
return loading(_that);case InvoiceDetailLoaded() when loaded != null:
return loaded(_that);case InvoiceDetailActionInProgress() when actionInProgress != null:
return actionInProgress(_that);case InvoiceDetailActionSuccess() when actionSuccess != null:
return actionSuccess(_that);case InvoiceDetailError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( Invoice invoice,  String nif)?  loaded,TResult Function( Invoice invoice,  String nif)?  actionInProgress,TResult Function( Invoice invoice,  String message,  String nif)?  actionSuccess,TResult Function( Failure failure)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InvoiceDetailInitial() when initial != null:
return initial();case InvoiceDetailLoading() when loading != null:
return loading();case InvoiceDetailLoaded() when loaded != null:
return loaded(_that.invoice,_that.nif);case InvoiceDetailActionInProgress() when actionInProgress != null:
return actionInProgress(_that.invoice,_that.nif);case InvoiceDetailActionSuccess() when actionSuccess != null:
return actionSuccess(_that.invoice,_that.message,_that.nif);case InvoiceDetailError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( Invoice invoice,  String nif)  loaded,required TResult Function( Invoice invoice,  String nif)  actionInProgress,required TResult Function( Invoice invoice,  String message,  String nif)  actionSuccess,required TResult Function( Failure failure)  error,}) {final _that = this;
switch (_that) {
case InvoiceDetailInitial():
return initial();case InvoiceDetailLoading():
return loading();case InvoiceDetailLoaded():
return loaded(_that.invoice,_that.nif);case InvoiceDetailActionInProgress():
return actionInProgress(_that.invoice,_that.nif);case InvoiceDetailActionSuccess():
return actionSuccess(_that.invoice,_that.message,_that.nif);case InvoiceDetailError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( Invoice invoice,  String nif)?  loaded,TResult? Function( Invoice invoice,  String nif)?  actionInProgress,TResult? Function( Invoice invoice,  String message,  String nif)?  actionSuccess,TResult? Function( Failure failure)?  error,}) {final _that = this;
switch (_that) {
case InvoiceDetailInitial() when initial != null:
return initial();case InvoiceDetailLoading() when loading != null:
return loading();case InvoiceDetailLoaded() when loaded != null:
return loaded(_that.invoice,_that.nif);case InvoiceDetailActionInProgress() when actionInProgress != null:
return actionInProgress(_that.invoice,_that.nif);case InvoiceDetailActionSuccess() when actionSuccess != null:
return actionSuccess(_that.invoice,_that.message,_that.nif);case InvoiceDetailError() when error != null:
return error(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class InvoiceDetailInitial implements InvoiceDetailState {
  const InvoiceDetailInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceDetailInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceDetailState.initial()';
}


}




/// @nodoc


class InvoiceDetailLoading implements InvoiceDetailState {
  const InvoiceDetailLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceDetailLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceDetailState.loading()';
}


}




/// @nodoc


class InvoiceDetailLoaded implements InvoiceDetailState {
  const InvoiceDetailLoaded({required this.invoice, this.nif = ''});
  

 final  Invoice invoice;
@JsonKey() final  String nif;

/// Create a copy of InvoiceDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceDetailLoadedCopyWith<InvoiceDetailLoaded> get copyWith => _$InvoiceDetailLoadedCopyWithImpl<InvoiceDetailLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceDetailLoaded&&(identical(other.invoice, invoice) || other.invoice == invoice)&&(identical(other.nif, nif) || other.nif == nif));
}


@override
int get hashCode => Object.hash(runtimeType,invoice,nif);

@override
String toString() {
  return 'InvoiceDetailState.loaded(invoice: $invoice, nif: $nif)';
}


}

/// @nodoc
abstract mixin class $InvoiceDetailLoadedCopyWith<$Res> implements $InvoiceDetailStateCopyWith<$Res> {
  factory $InvoiceDetailLoadedCopyWith(InvoiceDetailLoaded value, $Res Function(InvoiceDetailLoaded) _then) = _$InvoiceDetailLoadedCopyWithImpl;
@useResult
$Res call({
 Invoice invoice, String nif
});


$InvoiceCopyWith<$Res> get invoice;

}
/// @nodoc
class _$InvoiceDetailLoadedCopyWithImpl<$Res>
    implements $InvoiceDetailLoadedCopyWith<$Res> {
  _$InvoiceDetailLoadedCopyWithImpl(this._self, this._then);

  final InvoiceDetailLoaded _self;
  final $Res Function(InvoiceDetailLoaded) _then;

/// Create a copy of InvoiceDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? invoice = null,Object? nif = null,}) {
  return _then(InvoiceDetailLoaded(
invoice: null == invoice ? _self.invoice : invoice // ignore: cast_nullable_to_non_nullable
as Invoice,nif: null == nif ? _self.nif : nif // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of InvoiceDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceCopyWith<$Res> get invoice {
  
  return $InvoiceCopyWith<$Res>(_self.invoice, (value) {
    return _then(_self.copyWith(invoice: value));
  });
}
}

/// @nodoc


class InvoiceDetailActionInProgress implements InvoiceDetailState {
  const InvoiceDetailActionInProgress({required this.invoice, this.nif = ''});
  

 final  Invoice invoice;
@JsonKey() final  String nif;

/// Create a copy of InvoiceDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceDetailActionInProgressCopyWith<InvoiceDetailActionInProgress> get copyWith => _$InvoiceDetailActionInProgressCopyWithImpl<InvoiceDetailActionInProgress>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceDetailActionInProgress&&(identical(other.invoice, invoice) || other.invoice == invoice)&&(identical(other.nif, nif) || other.nif == nif));
}


@override
int get hashCode => Object.hash(runtimeType,invoice,nif);

@override
String toString() {
  return 'InvoiceDetailState.actionInProgress(invoice: $invoice, nif: $nif)';
}


}

/// @nodoc
abstract mixin class $InvoiceDetailActionInProgressCopyWith<$Res> implements $InvoiceDetailStateCopyWith<$Res> {
  factory $InvoiceDetailActionInProgressCopyWith(InvoiceDetailActionInProgress value, $Res Function(InvoiceDetailActionInProgress) _then) = _$InvoiceDetailActionInProgressCopyWithImpl;
@useResult
$Res call({
 Invoice invoice, String nif
});


$InvoiceCopyWith<$Res> get invoice;

}
/// @nodoc
class _$InvoiceDetailActionInProgressCopyWithImpl<$Res>
    implements $InvoiceDetailActionInProgressCopyWith<$Res> {
  _$InvoiceDetailActionInProgressCopyWithImpl(this._self, this._then);

  final InvoiceDetailActionInProgress _self;
  final $Res Function(InvoiceDetailActionInProgress) _then;

/// Create a copy of InvoiceDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? invoice = null,Object? nif = null,}) {
  return _then(InvoiceDetailActionInProgress(
invoice: null == invoice ? _self.invoice : invoice // ignore: cast_nullable_to_non_nullable
as Invoice,nif: null == nif ? _self.nif : nif // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of InvoiceDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceCopyWith<$Res> get invoice {
  
  return $InvoiceCopyWith<$Res>(_self.invoice, (value) {
    return _then(_self.copyWith(invoice: value));
  });
}
}

/// @nodoc


class InvoiceDetailActionSuccess implements InvoiceDetailState {
  const InvoiceDetailActionSuccess({required this.invoice, required this.message, this.nif = ''});
  

 final  Invoice invoice;
 final  String message;
@JsonKey() final  String nif;

/// Create a copy of InvoiceDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceDetailActionSuccessCopyWith<InvoiceDetailActionSuccess> get copyWith => _$InvoiceDetailActionSuccessCopyWithImpl<InvoiceDetailActionSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceDetailActionSuccess&&(identical(other.invoice, invoice) || other.invoice == invoice)&&(identical(other.message, message) || other.message == message)&&(identical(other.nif, nif) || other.nif == nif));
}


@override
int get hashCode => Object.hash(runtimeType,invoice,message,nif);

@override
String toString() {
  return 'InvoiceDetailState.actionSuccess(invoice: $invoice, message: $message, nif: $nif)';
}


}

/// @nodoc
abstract mixin class $InvoiceDetailActionSuccessCopyWith<$Res> implements $InvoiceDetailStateCopyWith<$Res> {
  factory $InvoiceDetailActionSuccessCopyWith(InvoiceDetailActionSuccess value, $Res Function(InvoiceDetailActionSuccess) _then) = _$InvoiceDetailActionSuccessCopyWithImpl;
@useResult
$Res call({
 Invoice invoice, String message, String nif
});


$InvoiceCopyWith<$Res> get invoice;

}
/// @nodoc
class _$InvoiceDetailActionSuccessCopyWithImpl<$Res>
    implements $InvoiceDetailActionSuccessCopyWith<$Res> {
  _$InvoiceDetailActionSuccessCopyWithImpl(this._self, this._then);

  final InvoiceDetailActionSuccess _self;
  final $Res Function(InvoiceDetailActionSuccess) _then;

/// Create a copy of InvoiceDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? invoice = null,Object? message = null,Object? nif = null,}) {
  return _then(InvoiceDetailActionSuccess(
invoice: null == invoice ? _self.invoice : invoice // ignore: cast_nullable_to_non_nullable
as Invoice,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,nif: null == nif ? _self.nif : nif // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of InvoiceDetailState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceCopyWith<$Res> get invoice {
  
  return $InvoiceCopyWith<$Res>(_self.invoice, (value) {
    return _then(_self.copyWith(invoice: value));
  });
}
}

/// @nodoc


class InvoiceDetailError implements InvoiceDetailState {
  const InvoiceDetailError(this.failure);
  

 final  Failure failure;

/// Create a copy of InvoiceDetailState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceDetailErrorCopyWith<InvoiceDetailError> get copyWith => _$InvoiceDetailErrorCopyWithImpl<InvoiceDetailError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceDetailError&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'InvoiceDetailState.error(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $InvoiceDetailErrorCopyWith<$Res> implements $InvoiceDetailStateCopyWith<$Res> {
  factory $InvoiceDetailErrorCopyWith(InvoiceDetailError value, $Res Function(InvoiceDetailError) _then) = _$InvoiceDetailErrorCopyWithImpl;
@useResult
$Res call({
 Failure failure
});




}
/// @nodoc
class _$InvoiceDetailErrorCopyWithImpl<$Res>
    implements $InvoiceDetailErrorCopyWith<$Res> {
  _$InvoiceDetailErrorCopyWithImpl(this._self, this._then);

  final InvoiceDetailError _self;
  final $Res Function(InvoiceDetailError) _then;

/// Create a copy of InvoiceDetailState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(InvoiceDetailError(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}


}

// dart format on
