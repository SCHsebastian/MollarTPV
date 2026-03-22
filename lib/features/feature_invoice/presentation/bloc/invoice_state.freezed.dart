// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invoice_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InvoiceState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceState()';
}


}

/// @nodoc
class $InvoiceStateCopyWith<$Res>  {
$InvoiceStateCopyWith(InvoiceState _, $Res Function(InvoiceState) __);
}


/// Adds pattern-matching-related methods to [InvoiceState].
extension InvoiceStatePatterns on InvoiceState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InvoiceInitial value)?  initial,TResult Function( InvoiceLoading value)?  loading,TResult Function( InvoiceSuccess value)?  success,TResult Function( InvoiceError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InvoiceInitial() when initial != null:
return initial(_that);case InvoiceLoading() when loading != null:
return loading(_that);case InvoiceSuccess() when success != null:
return success(_that);case InvoiceError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InvoiceInitial value)  initial,required TResult Function( InvoiceLoading value)  loading,required TResult Function( InvoiceSuccess value)  success,required TResult Function( InvoiceError value)  error,}){
final _that = this;
switch (_that) {
case InvoiceInitial():
return initial(_that);case InvoiceLoading():
return loading(_that);case InvoiceSuccess():
return success(_that);case InvoiceError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InvoiceInitial value)?  initial,TResult? Function( InvoiceLoading value)?  loading,TResult? Function( InvoiceSuccess value)?  success,TResult? Function( InvoiceError value)?  error,}){
final _that = this;
switch (_that) {
case InvoiceInitial() when initial != null:
return initial(_that);case InvoiceLoading() when loading != null:
return loading(_that);case InvoiceSuccess() when success != null:
return success(_that);case InvoiceError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( Invoice invoice)?  success,TResult Function( String message)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InvoiceInitial() when initial != null:
return initial();case InvoiceLoading() when loading != null:
return loading();case InvoiceSuccess() when success != null:
return success(_that.invoice);case InvoiceError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( Invoice invoice)  success,required TResult Function( String message)  error,}) {final _that = this;
switch (_that) {
case InvoiceInitial():
return initial();case InvoiceLoading():
return loading();case InvoiceSuccess():
return success(_that.invoice);case InvoiceError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( Invoice invoice)?  success,TResult? Function( String message)?  error,}) {final _that = this;
switch (_that) {
case InvoiceInitial() when initial != null:
return initial();case InvoiceLoading() when loading != null:
return loading();case InvoiceSuccess() when success != null:
return success(_that.invoice);case InvoiceError() when error != null:
return error(_that.message);case _:
  return null;

}
}

}

/// @nodoc


class InvoiceInitial implements InvoiceState {
  const InvoiceInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceState.initial()';
}


}




/// @nodoc


class InvoiceLoading implements InvoiceState {
  const InvoiceLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceState.loading()';
}


}




/// @nodoc


class InvoiceSuccess implements InvoiceState {
  const InvoiceSuccess({required this.invoice});
  

 final  Invoice invoice;

/// Create a copy of InvoiceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceSuccessCopyWith<InvoiceSuccess> get copyWith => _$InvoiceSuccessCopyWithImpl<InvoiceSuccess>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceSuccess&&(identical(other.invoice, invoice) || other.invoice == invoice));
}


@override
int get hashCode => Object.hash(runtimeType,invoice);

@override
String toString() {
  return 'InvoiceState.success(invoice: $invoice)';
}


}

/// @nodoc
abstract mixin class $InvoiceSuccessCopyWith<$Res> implements $InvoiceStateCopyWith<$Res> {
  factory $InvoiceSuccessCopyWith(InvoiceSuccess value, $Res Function(InvoiceSuccess) _then) = _$InvoiceSuccessCopyWithImpl;
@useResult
$Res call({
 Invoice invoice
});


$InvoiceCopyWith<$Res> get invoice;

}
/// @nodoc
class _$InvoiceSuccessCopyWithImpl<$Res>
    implements $InvoiceSuccessCopyWith<$Res> {
  _$InvoiceSuccessCopyWithImpl(this._self, this._then);

  final InvoiceSuccess _self;
  final $Res Function(InvoiceSuccess) _then;

/// Create a copy of InvoiceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? invoice = null,}) {
  return _then(InvoiceSuccess(
invoice: null == invoice ? _self.invoice : invoice // ignore: cast_nullable_to_non_nullable
as Invoice,
  ));
}

/// Create a copy of InvoiceState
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


class InvoiceError implements InvoiceState {
  const InvoiceError({required this.message});
  

 final  String message;

/// Create a copy of InvoiceState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceErrorCopyWith<InvoiceError> get copyWith => _$InvoiceErrorCopyWithImpl<InvoiceError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceError&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode => Object.hash(runtimeType,message);

@override
String toString() {
  return 'InvoiceState.error(message: $message)';
}


}

/// @nodoc
abstract mixin class $InvoiceErrorCopyWith<$Res> implements $InvoiceStateCopyWith<$Res> {
  factory $InvoiceErrorCopyWith(InvoiceError value, $Res Function(InvoiceError) _then) = _$InvoiceErrorCopyWithImpl;
@useResult
$Res call({
 String message
});




}
/// @nodoc
class _$InvoiceErrorCopyWithImpl<$Res>
    implements $InvoiceErrorCopyWith<$Res> {
  _$InvoiceErrorCopyWithImpl(this._self, this._then);

  final InvoiceError _self;
  final $Res Function(InvoiceError) _then;

/// Create a copy of InvoiceState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? message = null,}) {
  return _then(InvoiceError(
message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
