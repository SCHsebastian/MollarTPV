// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invoice_detail_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InvoiceDetailEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceDetailEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceDetailEvent()';
}


}

/// @nodoc
class $InvoiceDetailEventCopyWith<$Res>  {
$InvoiceDetailEventCopyWith(InvoiceDetailEvent _, $Res Function(InvoiceDetailEvent) __);
}


/// Adds pattern-matching-related methods to [InvoiceDetailEvent].
extension InvoiceDetailEventPatterns on InvoiceDetailEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FetchInvoiceEvent value)?  fetchInvoice,TResult Function( VoidInvoiceDetailEvent value)?  voidInvoice,TResult Function( ExportToPdfEvent value)?  exportToPdf,TResult Function( ReprintReceiptEvent value)?  reprintReceipt,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FetchInvoiceEvent() when fetchInvoice != null:
return fetchInvoice(_that);case VoidInvoiceDetailEvent() when voidInvoice != null:
return voidInvoice(_that);case ExportToPdfEvent() when exportToPdf != null:
return exportToPdf(_that);case ReprintReceiptEvent() when reprintReceipt != null:
return reprintReceipt(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FetchInvoiceEvent value)  fetchInvoice,required TResult Function( VoidInvoiceDetailEvent value)  voidInvoice,required TResult Function( ExportToPdfEvent value)  exportToPdf,required TResult Function( ReprintReceiptEvent value)  reprintReceipt,}){
final _that = this;
switch (_that) {
case FetchInvoiceEvent():
return fetchInvoice(_that);case VoidInvoiceDetailEvent():
return voidInvoice(_that);case ExportToPdfEvent():
return exportToPdf(_that);case ReprintReceiptEvent():
return reprintReceipt(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FetchInvoiceEvent value)?  fetchInvoice,TResult? Function( VoidInvoiceDetailEvent value)?  voidInvoice,TResult? Function( ExportToPdfEvent value)?  exportToPdf,TResult? Function( ReprintReceiptEvent value)?  reprintReceipt,}){
final _that = this;
switch (_that) {
case FetchInvoiceEvent() when fetchInvoice != null:
return fetchInvoice(_that);case VoidInvoiceDetailEvent() when voidInvoice != null:
return voidInvoice(_that);case ExportToPdfEvent() when exportToPdf != null:
return exportToPdf(_that);case ReprintReceiptEvent() when reprintReceipt != null:
return reprintReceipt(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String invoiceId)?  fetchInvoice,TResult Function()?  voidInvoice,TResult Function()?  exportToPdf,TResult Function()?  reprintReceipt,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FetchInvoiceEvent() when fetchInvoice != null:
return fetchInvoice(_that.invoiceId);case VoidInvoiceDetailEvent() when voidInvoice != null:
return voidInvoice();case ExportToPdfEvent() when exportToPdf != null:
return exportToPdf();case ReprintReceiptEvent() when reprintReceipt != null:
return reprintReceipt();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String invoiceId)  fetchInvoice,required TResult Function()  voidInvoice,required TResult Function()  exportToPdf,required TResult Function()  reprintReceipt,}) {final _that = this;
switch (_that) {
case FetchInvoiceEvent():
return fetchInvoice(_that.invoiceId);case VoidInvoiceDetailEvent():
return voidInvoice();case ExportToPdfEvent():
return exportToPdf();case ReprintReceiptEvent():
return reprintReceipt();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String invoiceId)?  fetchInvoice,TResult? Function()?  voidInvoice,TResult? Function()?  exportToPdf,TResult? Function()?  reprintReceipt,}) {final _that = this;
switch (_that) {
case FetchInvoiceEvent() when fetchInvoice != null:
return fetchInvoice(_that.invoiceId);case VoidInvoiceDetailEvent() when voidInvoice != null:
return voidInvoice();case ExportToPdfEvent() when exportToPdf != null:
return exportToPdf();case ReprintReceiptEvent() when reprintReceipt != null:
return reprintReceipt();case _:
  return null;

}
}

}

/// @nodoc


class FetchInvoiceEvent implements InvoiceDetailEvent {
  const FetchInvoiceEvent(this.invoiceId);
  

 final  String invoiceId;

/// Create a copy of InvoiceDetailEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FetchInvoiceEventCopyWith<FetchInvoiceEvent> get copyWith => _$FetchInvoiceEventCopyWithImpl<FetchInvoiceEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FetchInvoiceEvent&&(identical(other.invoiceId, invoiceId) || other.invoiceId == invoiceId));
}


@override
int get hashCode => Object.hash(runtimeType,invoiceId);

@override
String toString() {
  return 'InvoiceDetailEvent.fetchInvoice(invoiceId: $invoiceId)';
}


}

/// @nodoc
abstract mixin class $FetchInvoiceEventCopyWith<$Res> implements $InvoiceDetailEventCopyWith<$Res> {
  factory $FetchInvoiceEventCopyWith(FetchInvoiceEvent value, $Res Function(FetchInvoiceEvent) _then) = _$FetchInvoiceEventCopyWithImpl;
@useResult
$Res call({
 String invoiceId
});




}
/// @nodoc
class _$FetchInvoiceEventCopyWithImpl<$Res>
    implements $FetchInvoiceEventCopyWith<$Res> {
  _$FetchInvoiceEventCopyWithImpl(this._self, this._then);

  final FetchInvoiceEvent _self;
  final $Res Function(FetchInvoiceEvent) _then;

/// Create a copy of InvoiceDetailEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? invoiceId = null,}) {
  return _then(FetchInvoiceEvent(
null == invoiceId ? _self.invoiceId : invoiceId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class VoidInvoiceDetailEvent implements InvoiceDetailEvent {
  const VoidInvoiceDetailEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoidInvoiceDetailEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceDetailEvent.voidInvoice()';
}


}




/// @nodoc


class ExportToPdfEvent implements InvoiceDetailEvent {
  const ExportToPdfEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExportToPdfEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceDetailEvent.exportToPdf()';
}


}




/// @nodoc


class ReprintReceiptEvent implements InvoiceDetailEvent {
  const ReprintReceiptEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReprintReceiptEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceDetailEvent.reprintReceipt()';
}


}




// dart format on
