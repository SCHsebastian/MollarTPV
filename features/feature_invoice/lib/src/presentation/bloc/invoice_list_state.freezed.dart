// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invoice_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InvoiceListState {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceListState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceListState()';
}


}

/// @nodoc
class $InvoiceListStateCopyWith<$Res>  {
$InvoiceListStateCopyWith(InvoiceListState _, $Res Function(InvoiceListState) __);
}


/// Adds pattern-matching-related methods to [InvoiceListState].
extension InvoiceListStatePatterns on InvoiceListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InvoiceListInitial value)?  initial,TResult Function( InvoiceListLoading value)?  loading,TResult Function( InvoiceListLoaded value)?  loaded,TResult Function( InvoiceListError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InvoiceListInitial() when initial != null:
return initial(_that);case InvoiceListLoading() when loading != null:
return loading(_that);case InvoiceListLoaded() when loaded != null:
return loaded(_that);case InvoiceListError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InvoiceListInitial value)  initial,required TResult Function( InvoiceListLoading value)  loading,required TResult Function( InvoiceListLoaded value)  loaded,required TResult Function( InvoiceListError value)  error,}){
final _that = this;
switch (_that) {
case InvoiceListInitial():
return initial(_that);case InvoiceListLoading():
return loading(_that);case InvoiceListLoaded():
return loaded(_that);case InvoiceListError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InvoiceListInitial value)?  initial,TResult? Function( InvoiceListLoading value)?  loading,TResult? Function( InvoiceListLoaded value)?  loaded,TResult? Function( InvoiceListError value)?  error,}){
final _that = this;
switch (_that) {
case InvoiceListInitial() when initial != null:
return initial(_that);case InvoiceListLoading() when loading != null:
return loading(_that);case InvoiceListLoaded() when loaded != null:
return loaded(_that);case InvoiceListError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( List<Invoice> invoices,  String? selectedInvoiceId,  DateTimeRange? dateFilter,  List<InvoiceStatus> statusFilter)?  loaded,TResult Function( Failure failure)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InvoiceListInitial() when initial != null:
return initial();case InvoiceListLoading() when loading != null:
return loading();case InvoiceListLoaded() when loaded != null:
return loaded(_that.invoices,_that.selectedInvoiceId,_that.dateFilter,_that.statusFilter);case InvoiceListError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( List<Invoice> invoices,  String? selectedInvoiceId,  DateTimeRange? dateFilter,  List<InvoiceStatus> statusFilter)  loaded,required TResult Function( Failure failure)  error,}) {final _that = this;
switch (_that) {
case InvoiceListInitial():
return initial();case InvoiceListLoading():
return loading();case InvoiceListLoaded():
return loaded(_that.invoices,_that.selectedInvoiceId,_that.dateFilter,_that.statusFilter);case InvoiceListError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( List<Invoice> invoices,  String? selectedInvoiceId,  DateTimeRange? dateFilter,  List<InvoiceStatus> statusFilter)?  loaded,TResult? Function( Failure failure)?  error,}) {final _that = this;
switch (_that) {
case InvoiceListInitial() when initial != null:
return initial();case InvoiceListLoading() when loading != null:
return loading();case InvoiceListLoaded() when loaded != null:
return loaded(_that.invoices,_that.selectedInvoiceId,_that.dateFilter,_that.statusFilter);case InvoiceListError() when error != null:
return error(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class InvoiceListInitial implements InvoiceListState {
  const InvoiceListInitial();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceListInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceListState.initial()';
}


}




/// @nodoc


class InvoiceListLoading implements InvoiceListState {
  const InvoiceListLoading();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceListLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceListState.loading()';
}


}




/// @nodoc


class InvoiceListLoaded implements InvoiceListState {
  const InvoiceListLoaded({required final  List<Invoice> invoices, this.selectedInvoiceId, this.dateFilter, final  List<InvoiceStatus> statusFilter = const []}): _invoices = invoices,_statusFilter = statusFilter;
  

 final  List<Invoice> _invoices;
 List<Invoice> get invoices {
  if (_invoices is EqualUnmodifiableListView) return _invoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_invoices);
}

 final  String? selectedInvoiceId;
 final  DateTimeRange? dateFilter;
 final  List<InvoiceStatus> _statusFilter;
@JsonKey() List<InvoiceStatus> get statusFilter {
  if (_statusFilter is EqualUnmodifiableListView) return _statusFilter;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_statusFilter);
}


/// Create a copy of InvoiceListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceListLoadedCopyWith<InvoiceListLoaded> get copyWith => _$InvoiceListLoadedCopyWithImpl<InvoiceListLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceListLoaded&&const DeepCollectionEquality().equals(other._invoices, _invoices)&&(identical(other.selectedInvoiceId, selectedInvoiceId) || other.selectedInvoiceId == selectedInvoiceId)&&(identical(other.dateFilter, dateFilter) || other.dateFilter == dateFilter)&&const DeepCollectionEquality().equals(other._statusFilter, _statusFilter));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_invoices),selectedInvoiceId,dateFilter,const DeepCollectionEquality().hash(_statusFilter));

@override
String toString() {
  return 'InvoiceListState.loaded(invoices: $invoices, selectedInvoiceId: $selectedInvoiceId, dateFilter: $dateFilter, statusFilter: $statusFilter)';
}


}

/// @nodoc
abstract mixin class $InvoiceListLoadedCopyWith<$Res> implements $InvoiceListStateCopyWith<$Res> {
  factory $InvoiceListLoadedCopyWith(InvoiceListLoaded value, $Res Function(InvoiceListLoaded) _then) = _$InvoiceListLoadedCopyWithImpl;
@useResult
$Res call({
 List<Invoice> invoices, String? selectedInvoiceId, DateTimeRange? dateFilter, List<InvoiceStatus> statusFilter
});




}
/// @nodoc
class _$InvoiceListLoadedCopyWithImpl<$Res>
    implements $InvoiceListLoadedCopyWith<$Res> {
  _$InvoiceListLoadedCopyWithImpl(this._self, this._then);

  final InvoiceListLoaded _self;
  final $Res Function(InvoiceListLoaded) _then;

/// Create a copy of InvoiceListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? invoices = null,Object? selectedInvoiceId = freezed,Object? dateFilter = freezed,Object? statusFilter = null,}) {
  return _then(InvoiceListLoaded(
invoices: null == invoices ? _self._invoices : invoices // ignore: cast_nullable_to_non_nullable
as List<Invoice>,selectedInvoiceId: freezed == selectedInvoiceId ? _self.selectedInvoiceId : selectedInvoiceId // ignore: cast_nullable_to_non_nullable
as String?,dateFilter: freezed == dateFilter ? _self.dateFilter : dateFilter // ignore: cast_nullable_to_non_nullable
as DateTimeRange?,statusFilter: null == statusFilter ? _self._statusFilter : statusFilter // ignore: cast_nullable_to_non_nullable
as List<InvoiceStatus>,
  ));
}


}

/// @nodoc


class InvoiceListError implements InvoiceListState {
  const InvoiceListError(this.failure);
  

 final  Failure failure;

/// Create a copy of InvoiceListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceListErrorCopyWith<InvoiceListError> get copyWith => _$InvoiceListErrorCopyWithImpl<InvoiceListError>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceListError&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode => Object.hash(runtimeType,failure);

@override
String toString() {
  return 'InvoiceListState.error(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $InvoiceListErrorCopyWith<$Res> implements $InvoiceListStateCopyWith<$Res> {
  factory $InvoiceListErrorCopyWith(InvoiceListError value, $Res Function(InvoiceListError) _then) = _$InvoiceListErrorCopyWithImpl;
@useResult
$Res call({
 Failure failure
});




}
/// @nodoc
class _$InvoiceListErrorCopyWithImpl<$Res>
    implements $InvoiceListErrorCopyWith<$Res> {
  _$InvoiceListErrorCopyWithImpl(this._self, this._then);

  final InvoiceListError _self;
  final $Res Function(InvoiceListError) _then;

/// Create a copy of InvoiceListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(InvoiceListError(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}


}

// dart format on
