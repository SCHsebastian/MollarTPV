// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invoice.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InvoiceLineItem {

 String get description; int get quantity; Money get unitPrice; IvaType get ivaType; String? get productId;/// Index of the parent line item. Null for normal items.
/// Non-null for complement sub-lines (points to parent's index in the list).
 int? get parentLineIndex;
/// Create a copy of InvoiceLineItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceLineItemCopyWith<InvoiceLineItem> get copyWith => _$InvoiceLineItemCopyWithImpl<InvoiceLineItem>(this as InvoiceLineItem, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceLineItem&&(identical(other.description, description) || other.description == description)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.ivaType, ivaType) || other.ivaType == ivaType)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.parentLineIndex, parentLineIndex) || other.parentLineIndex == parentLineIndex));
}


@override
int get hashCode => Object.hash(runtimeType,description,quantity,unitPrice,ivaType,productId,parentLineIndex);

@override
String toString() {
  return 'InvoiceLineItem(description: $description, quantity: $quantity, unitPrice: $unitPrice, ivaType: $ivaType, productId: $productId, parentLineIndex: $parentLineIndex)';
}


}

/// @nodoc
abstract mixin class $InvoiceLineItemCopyWith<$Res>  {
  factory $InvoiceLineItemCopyWith(InvoiceLineItem value, $Res Function(InvoiceLineItem) _then) = _$InvoiceLineItemCopyWithImpl;
@useResult
$Res call({
 String description, int quantity, Money unitPrice, IvaType ivaType, String? productId, int? parentLineIndex
});




}
/// @nodoc
class _$InvoiceLineItemCopyWithImpl<$Res>
    implements $InvoiceLineItemCopyWith<$Res> {
  _$InvoiceLineItemCopyWithImpl(this._self, this._then);

  final InvoiceLineItem _self;
  final $Res Function(InvoiceLineItem) _then;

/// Create a copy of InvoiceLineItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? description = null,Object? quantity = null,Object? unitPrice = null,Object? ivaType = null,Object? productId = freezed,Object? parentLineIndex = freezed,}) {
  return _then(_self.copyWith(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as Money,ivaType: null == ivaType ? _self.ivaType : ivaType // ignore: cast_nullable_to_non_nullable
as IvaType,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,parentLineIndex: freezed == parentLineIndex ? _self.parentLineIndex : parentLineIndex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [InvoiceLineItem].
extension InvoiceLineItemPatterns on InvoiceLineItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvoiceLineItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvoiceLineItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvoiceLineItem value)  $default,){
final _that = this;
switch (_that) {
case _InvoiceLineItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvoiceLineItem value)?  $default,){
final _that = this;
switch (_that) {
case _InvoiceLineItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String description,  int quantity,  Money unitPrice,  IvaType ivaType,  String? productId,  int? parentLineIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvoiceLineItem() when $default != null:
return $default(_that.description,_that.quantity,_that.unitPrice,_that.ivaType,_that.productId,_that.parentLineIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String description,  int quantity,  Money unitPrice,  IvaType ivaType,  String? productId,  int? parentLineIndex)  $default,) {final _that = this;
switch (_that) {
case _InvoiceLineItem():
return $default(_that.description,_that.quantity,_that.unitPrice,_that.ivaType,_that.productId,_that.parentLineIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String description,  int quantity,  Money unitPrice,  IvaType ivaType,  String? productId,  int? parentLineIndex)?  $default,) {final _that = this;
switch (_that) {
case _InvoiceLineItem() when $default != null:
return $default(_that.description,_that.quantity,_that.unitPrice,_that.ivaType,_that.productId,_that.parentLineIndex);case _:
  return null;

}
}

}

/// @nodoc


class _InvoiceLineItem extends InvoiceLineItem {
  const _InvoiceLineItem({required this.description, required this.quantity, required this.unitPrice, required this.ivaType, this.productId, this.parentLineIndex}): super._();
  

@override final  String description;
@override final  int quantity;
@override final  Money unitPrice;
@override final  IvaType ivaType;
@override final  String? productId;
/// Index of the parent line item. Null for normal items.
/// Non-null for complement sub-lines (points to parent's index in the list).
@override final  int? parentLineIndex;

/// Create a copy of InvoiceLineItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvoiceLineItemCopyWith<_InvoiceLineItem> get copyWith => __$InvoiceLineItemCopyWithImpl<_InvoiceLineItem>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvoiceLineItem&&(identical(other.description, description) || other.description == description)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.ivaType, ivaType) || other.ivaType == ivaType)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.parentLineIndex, parentLineIndex) || other.parentLineIndex == parentLineIndex));
}


@override
int get hashCode => Object.hash(runtimeType,description,quantity,unitPrice,ivaType,productId,parentLineIndex);

@override
String toString() {
  return 'InvoiceLineItem(description: $description, quantity: $quantity, unitPrice: $unitPrice, ivaType: $ivaType, productId: $productId, parentLineIndex: $parentLineIndex)';
}


}

/// @nodoc
abstract mixin class _$InvoiceLineItemCopyWith<$Res> implements $InvoiceLineItemCopyWith<$Res> {
  factory _$InvoiceLineItemCopyWith(_InvoiceLineItem value, $Res Function(_InvoiceLineItem) _then) = __$InvoiceLineItemCopyWithImpl;
@override @useResult
$Res call({
 String description, int quantity, Money unitPrice, IvaType ivaType, String? productId, int? parentLineIndex
});




}
/// @nodoc
class __$InvoiceLineItemCopyWithImpl<$Res>
    implements _$InvoiceLineItemCopyWith<$Res> {
  __$InvoiceLineItemCopyWithImpl(this._self, this._then);

  final _InvoiceLineItem _self;
  final $Res Function(_InvoiceLineItem) _then;

/// Create a copy of InvoiceLineItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? description = null,Object? quantity = null,Object? unitPrice = null,Object? ivaType = null,Object? productId = freezed,Object? parentLineIndex = freezed,}) {
  return _then(_InvoiceLineItem(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as Money,ivaType: null == ivaType ? _self.ivaType : ivaType // ignore: cast_nullable_to_non_nullable
as IvaType,productId: freezed == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String?,parentLineIndex: freezed == parentLineIndex ? _self.parentLineIndex : parentLineIndex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$Invoice {

 String get id; InvoiceSeries get seriesPrefix; int get sequentialNumber; InvoiceType get invoiceType; List<InvoiceLineItem> get lineItems; List<TaxBreakdown> get taxBreakdowns; Money get totalAmount; Money get totalTax; DateTime get issuedAt; DateTime get generatedAt; InvoiceStatus get status; List<PaymentEntry> get payments; String? get clientId; InvoiceHash? get currentHash; InvoiceHash? get previousHash; String? get rectifiedInvoiceId; CorrectionMethod? get correctionMethod;
/// Create a copy of Invoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceCopyWith<Invoice> get copyWith => _$InvoiceCopyWithImpl<Invoice>(this as Invoice, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Invoice&&(identical(other.id, id) || other.id == id)&&(identical(other.seriesPrefix, seriesPrefix) || other.seriesPrefix == seriesPrefix)&&(identical(other.sequentialNumber, sequentialNumber) || other.sequentialNumber == sequentialNumber)&&(identical(other.invoiceType, invoiceType) || other.invoiceType == invoiceType)&&const DeepCollectionEquality().equals(other.lineItems, lineItems)&&const DeepCollectionEquality().equals(other.taxBreakdowns, taxBreakdowns)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.totalTax, totalTax) || other.totalTax == totalTax)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.payments, payments)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.currentHash, currentHash) || other.currentHash == currentHash)&&(identical(other.previousHash, previousHash) || other.previousHash == previousHash)&&(identical(other.rectifiedInvoiceId, rectifiedInvoiceId) || other.rectifiedInvoiceId == rectifiedInvoiceId)&&(identical(other.correctionMethod, correctionMethod) || other.correctionMethod == correctionMethod));
}


@override
int get hashCode => Object.hash(runtimeType,id,seriesPrefix,sequentialNumber,invoiceType,const DeepCollectionEquality().hash(lineItems),const DeepCollectionEquality().hash(taxBreakdowns),totalAmount,totalTax,issuedAt,generatedAt,status,const DeepCollectionEquality().hash(payments),clientId,currentHash,previousHash,rectifiedInvoiceId,correctionMethod);

@override
String toString() {
  return 'Invoice(id: $id, seriesPrefix: $seriesPrefix, sequentialNumber: $sequentialNumber, invoiceType: $invoiceType, lineItems: $lineItems, taxBreakdowns: $taxBreakdowns, totalAmount: $totalAmount, totalTax: $totalTax, issuedAt: $issuedAt, generatedAt: $generatedAt, status: $status, payments: $payments, clientId: $clientId, currentHash: $currentHash, previousHash: $previousHash, rectifiedInvoiceId: $rectifiedInvoiceId, correctionMethod: $correctionMethod)';
}


}

/// @nodoc
abstract mixin class $InvoiceCopyWith<$Res>  {
  factory $InvoiceCopyWith(Invoice value, $Res Function(Invoice) _then) = _$InvoiceCopyWithImpl;
@useResult
$Res call({
 String id, InvoiceSeries seriesPrefix, int sequentialNumber, InvoiceType invoiceType, List<InvoiceLineItem> lineItems, List<TaxBreakdown> taxBreakdowns, Money totalAmount, Money totalTax, DateTime issuedAt, DateTime generatedAt, InvoiceStatus status, List<PaymentEntry> payments, String? clientId, InvoiceHash? currentHash, InvoiceHash? previousHash, String? rectifiedInvoiceId, CorrectionMethod? correctionMethod
});




}
/// @nodoc
class _$InvoiceCopyWithImpl<$Res>
    implements $InvoiceCopyWith<$Res> {
  _$InvoiceCopyWithImpl(this._self, this._then);

  final Invoice _self;
  final $Res Function(Invoice) _then;

/// Create a copy of Invoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? seriesPrefix = null,Object? sequentialNumber = null,Object? invoiceType = null,Object? lineItems = null,Object? taxBreakdowns = null,Object? totalAmount = null,Object? totalTax = null,Object? issuedAt = null,Object? generatedAt = null,Object? status = null,Object? payments = null,Object? clientId = freezed,Object? currentHash = freezed,Object? previousHash = freezed,Object? rectifiedInvoiceId = freezed,Object? correctionMethod = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,seriesPrefix: null == seriesPrefix ? _self.seriesPrefix : seriesPrefix // ignore: cast_nullable_to_non_nullable
as InvoiceSeries,sequentialNumber: null == sequentialNumber ? _self.sequentialNumber : sequentialNumber // ignore: cast_nullable_to_non_nullable
as int,invoiceType: null == invoiceType ? _self.invoiceType : invoiceType // ignore: cast_nullable_to_non_nullable
as InvoiceType,lineItems: null == lineItems ? _self.lineItems : lineItems // ignore: cast_nullable_to_non_nullable
as List<InvoiceLineItem>,taxBreakdowns: null == taxBreakdowns ? _self.taxBreakdowns : taxBreakdowns // ignore: cast_nullable_to_non_nullable
as List<TaxBreakdown>,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as Money,totalTax: null == totalTax ? _self.totalTax : totalTax // ignore: cast_nullable_to_non_nullable
as Money,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as InvoiceStatus,payments: null == payments ? _self.payments : payments // ignore: cast_nullable_to_non_nullable
as List<PaymentEntry>,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,currentHash: freezed == currentHash ? _self.currentHash : currentHash // ignore: cast_nullable_to_non_nullable
as InvoiceHash?,previousHash: freezed == previousHash ? _self.previousHash : previousHash // ignore: cast_nullable_to_non_nullable
as InvoiceHash?,rectifiedInvoiceId: freezed == rectifiedInvoiceId ? _self.rectifiedInvoiceId : rectifiedInvoiceId // ignore: cast_nullable_to_non_nullable
as String?,correctionMethod: freezed == correctionMethod ? _self.correctionMethod : correctionMethod // ignore: cast_nullable_to_non_nullable
as CorrectionMethod?,
  ));
}

}


/// Adds pattern-matching-related methods to [Invoice].
extension InvoicePatterns on Invoice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Invoice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Invoice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Invoice value)  $default,){
final _that = this;
switch (_that) {
case _Invoice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Invoice value)?  $default,){
final _that = this;
switch (_that) {
case _Invoice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  InvoiceSeries seriesPrefix,  int sequentialNumber,  InvoiceType invoiceType,  List<InvoiceLineItem> lineItems,  List<TaxBreakdown> taxBreakdowns,  Money totalAmount,  Money totalTax,  DateTime issuedAt,  DateTime generatedAt,  InvoiceStatus status,  List<PaymentEntry> payments,  String? clientId,  InvoiceHash? currentHash,  InvoiceHash? previousHash,  String? rectifiedInvoiceId,  CorrectionMethod? correctionMethod)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Invoice() when $default != null:
return $default(_that.id,_that.seriesPrefix,_that.sequentialNumber,_that.invoiceType,_that.lineItems,_that.taxBreakdowns,_that.totalAmount,_that.totalTax,_that.issuedAt,_that.generatedAt,_that.status,_that.payments,_that.clientId,_that.currentHash,_that.previousHash,_that.rectifiedInvoiceId,_that.correctionMethod);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  InvoiceSeries seriesPrefix,  int sequentialNumber,  InvoiceType invoiceType,  List<InvoiceLineItem> lineItems,  List<TaxBreakdown> taxBreakdowns,  Money totalAmount,  Money totalTax,  DateTime issuedAt,  DateTime generatedAt,  InvoiceStatus status,  List<PaymentEntry> payments,  String? clientId,  InvoiceHash? currentHash,  InvoiceHash? previousHash,  String? rectifiedInvoiceId,  CorrectionMethod? correctionMethod)  $default,) {final _that = this;
switch (_that) {
case _Invoice():
return $default(_that.id,_that.seriesPrefix,_that.sequentialNumber,_that.invoiceType,_that.lineItems,_that.taxBreakdowns,_that.totalAmount,_that.totalTax,_that.issuedAt,_that.generatedAt,_that.status,_that.payments,_that.clientId,_that.currentHash,_that.previousHash,_that.rectifiedInvoiceId,_that.correctionMethod);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  InvoiceSeries seriesPrefix,  int sequentialNumber,  InvoiceType invoiceType,  List<InvoiceLineItem> lineItems,  List<TaxBreakdown> taxBreakdowns,  Money totalAmount,  Money totalTax,  DateTime issuedAt,  DateTime generatedAt,  InvoiceStatus status,  List<PaymentEntry> payments,  String? clientId,  InvoiceHash? currentHash,  InvoiceHash? previousHash,  String? rectifiedInvoiceId,  CorrectionMethod? correctionMethod)?  $default,) {final _that = this;
switch (_that) {
case _Invoice() when $default != null:
return $default(_that.id,_that.seriesPrefix,_that.sequentialNumber,_that.invoiceType,_that.lineItems,_that.taxBreakdowns,_that.totalAmount,_that.totalTax,_that.issuedAt,_that.generatedAt,_that.status,_that.payments,_that.clientId,_that.currentHash,_that.previousHash,_that.rectifiedInvoiceId,_that.correctionMethod);case _:
  return null;

}
}

}

/// @nodoc


class _Invoice extends Invoice {
  const _Invoice({required this.id, required this.seriesPrefix, required this.sequentialNumber, required this.invoiceType, required final  List<InvoiceLineItem> lineItems, required final  List<TaxBreakdown> taxBreakdowns, required this.totalAmount, required this.totalTax, required this.issuedAt, required this.generatedAt, required this.status, final  List<PaymentEntry> payments = const [], this.clientId, this.currentHash, this.previousHash, this.rectifiedInvoiceId, this.correctionMethod}): assert((invoiceType == InvoiceType.r1 || invoiceType == InvoiceType.r5) ? (rectifiedInvoiceId != null && correctionMethod != null) : (rectifiedInvoiceId == null && correctionMethod == null), 'R-type invoices require rectifiedInvoiceId and correctionMethod; F-types must not have them'),_lineItems = lineItems,_taxBreakdowns = taxBreakdowns,_payments = payments,super._();
  

@override final  String id;
@override final  InvoiceSeries seriesPrefix;
@override final  int sequentialNumber;
@override final  InvoiceType invoiceType;
 final  List<InvoiceLineItem> _lineItems;
@override List<InvoiceLineItem> get lineItems {
  if (_lineItems is EqualUnmodifiableListView) return _lineItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lineItems);
}

 final  List<TaxBreakdown> _taxBreakdowns;
@override List<TaxBreakdown> get taxBreakdowns {
  if (_taxBreakdowns is EqualUnmodifiableListView) return _taxBreakdowns;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_taxBreakdowns);
}

@override final  Money totalAmount;
@override final  Money totalTax;
@override final  DateTime issuedAt;
@override final  DateTime generatedAt;
@override final  InvoiceStatus status;
 final  List<PaymentEntry> _payments;
@override@JsonKey() List<PaymentEntry> get payments {
  if (_payments is EqualUnmodifiableListView) return _payments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payments);
}

@override final  String? clientId;
@override final  InvoiceHash? currentHash;
@override final  InvoiceHash? previousHash;
@override final  String? rectifiedInvoiceId;
@override final  CorrectionMethod? correctionMethod;

/// Create a copy of Invoice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvoiceCopyWith<_Invoice> get copyWith => __$InvoiceCopyWithImpl<_Invoice>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Invoice&&(identical(other.id, id) || other.id == id)&&(identical(other.seriesPrefix, seriesPrefix) || other.seriesPrefix == seriesPrefix)&&(identical(other.sequentialNumber, sequentialNumber) || other.sequentialNumber == sequentialNumber)&&(identical(other.invoiceType, invoiceType) || other.invoiceType == invoiceType)&&const DeepCollectionEquality().equals(other._lineItems, _lineItems)&&const DeepCollectionEquality().equals(other._taxBreakdowns, _taxBreakdowns)&&(identical(other.totalAmount, totalAmount) || other.totalAmount == totalAmount)&&(identical(other.totalTax, totalTax) || other.totalTax == totalTax)&&(identical(other.issuedAt, issuedAt) || other.issuedAt == issuedAt)&&(identical(other.generatedAt, generatedAt) || other.generatedAt == generatedAt)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other._payments, _payments)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.currentHash, currentHash) || other.currentHash == currentHash)&&(identical(other.previousHash, previousHash) || other.previousHash == previousHash)&&(identical(other.rectifiedInvoiceId, rectifiedInvoiceId) || other.rectifiedInvoiceId == rectifiedInvoiceId)&&(identical(other.correctionMethod, correctionMethod) || other.correctionMethod == correctionMethod));
}


@override
int get hashCode => Object.hash(runtimeType,id,seriesPrefix,sequentialNumber,invoiceType,const DeepCollectionEquality().hash(_lineItems),const DeepCollectionEquality().hash(_taxBreakdowns),totalAmount,totalTax,issuedAt,generatedAt,status,const DeepCollectionEquality().hash(_payments),clientId,currentHash,previousHash,rectifiedInvoiceId,correctionMethod);

@override
String toString() {
  return 'Invoice(id: $id, seriesPrefix: $seriesPrefix, sequentialNumber: $sequentialNumber, invoiceType: $invoiceType, lineItems: $lineItems, taxBreakdowns: $taxBreakdowns, totalAmount: $totalAmount, totalTax: $totalTax, issuedAt: $issuedAt, generatedAt: $generatedAt, status: $status, payments: $payments, clientId: $clientId, currentHash: $currentHash, previousHash: $previousHash, rectifiedInvoiceId: $rectifiedInvoiceId, correctionMethod: $correctionMethod)';
}


}

/// @nodoc
abstract mixin class _$InvoiceCopyWith<$Res> implements $InvoiceCopyWith<$Res> {
  factory _$InvoiceCopyWith(_Invoice value, $Res Function(_Invoice) _then) = __$InvoiceCopyWithImpl;
@override @useResult
$Res call({
 String id, InvoiceSeries seriesPrefix, int sequentialNumber, InvoiceType invoiceType, List<InvoiceLineItem> lineItems, List<TaxBreakdown> taxBreakdowns, Money totalAmount, Money totalTax, DateTime issuedAt, DateTime generatedAt, InvoiceStatus status, List<PaymentEntry> payments, String? clientId, InvoiceHash? currentHash, InvoiceHash? previousHash, String? rectifiedInvoiceId, CorrectionMethod? correctionMethod
});




}
/// @nodoc
class __$InvoiceCopyWithImpl<$Res>
    implements _$InvoiceCopyWith<$Res> {
  __$InvoiceCopyWithImpl(this._self, this._then);

  final _Invoice _self;
  final $Res Function(_Invoice) _then;

/// Create a copy of Invoice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? seriesPrefix = null,Object? sequentialNumber = null,Object? invoiceType = null,Object? lineItems = null,Object? taxBreakdowns = null,Object? totalAmount = null,Object? totalTax = null,Object? issuedAt = null,Object? generatedAt = null,Object? status = null,Object? payments = null,Object? clientId = freezed,Object? currentHash = freezed,Object? previousHash = freezed,Object? rectifiedInvoiceId = freezed,Object? correctionMethod = freezed,}) {
  return _then(_Invoice(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,seriesPrefix: null == seriesPrefix ? _self.seriesPrefix : seriesPrefix // ignore: cast_nullable_to_non_nullable
as InvoiceSeries,sequentialNumber: null == sequentialNumber ? _self.sequentialNumber : sequentialNumber // ignore: cast_nullable_to_non_nullable
as int,invoiceType: null == invoiceType ? _self.invoiceType : invoiceType // ignore: cast_nullable_to_non_nullable
as InvoiceType,lineItems: null == lineItems ? _self._lineItems : lineItems // ignore: cast_nullable_to_non_nullable
as List<InvoiceLineItem>,taxBreakdowns: null == taxBreakdowns ? _self._taxBreakdowns : taxBreakdowns // ignore: cast_nullable_to_non_nullable
as List<TaxBreakdown>,totalAmount: null == totalAmount ? _self.totalAmount : totalAmount // ignore: cast_nullable_to_non_nullable
as Money,totalTax: null == totalTax ? _self.totalTax : totalTax // ignore: cast_nullable_to_non_nullable
as Money,issuedAt: null == issuedAt ? _self.issuedAt : issuedAt // ignore: cast_nullable_to_non_nullable
as DateTime,generatedAt: null == generatedAt ? _self.generatedAt : generatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as InvoiceStatus,payments: null == payments ? _self._payments : payments // ignore: cast_nullable_to_non_nullable
as List<PaymentEntry>,clientId: freezed == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String?,currentHash: freezed == currentHash ? _self.currentHash : currentHash // ignore: cast_nullable_to_non_nullable
as InvoiceHash?,previousHash: freezed == previousHash ? _self.previousHash : previousHash // ignore: cast_nullable_to_non_nullable
as InvoiceHash?,rectifiedInvoiceId: freezed == rectifiedInvoiceId ? _self.rectifiedInvoiceId : rectifiedInvoiceId // ignore: cast_nullable_to_non_nullable
as String?,correctionMethod: freezed == correctionMethod ? _self.correctionMethod : correctionMethod // ignore: cast_nullable_to_non_nullable
as CorrectionMethod?,
  ));
}


}

// dart format on
