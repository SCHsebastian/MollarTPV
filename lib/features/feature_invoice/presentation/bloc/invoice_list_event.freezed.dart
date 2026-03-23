// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invoice_list_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InvoiceListEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceListEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceListEvent()';
}


}

/// @nodoc
class $InvoiceListEventCopyWith<$Res>  {
$InvoiceListEventCopyWith(InvoiceListEvent _, $Res Function(InvoiceListEvent) __);
}


/// Adds pattern-matching-related methods to [InvoiceListEvent].
extension InvoiceListEventPatterns on InvoiceListEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FetchInvoicesEvent value)?  fetchInvoices,TResult Function( FilterByDateEvent value)?  filterByDate,TResult Function( FilterByStatusEvent value)?  filterByStatus,TResult Function( ClearFiltersEvent value)?  clearFilters,TResult Function( SelectInvoiceEvent value)?  selectInvoice,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FetchInvoicesEvent() when fetchInvoices != null:
return fetchInvoices(_that);case FilterByDateEvent() when filterByDate != null:
return filterByDate(_that);case FilterByStatusEvent() when filterByStatus != null:
return filterByStatus(_that);case ClearFiltersEvent() when clearFilters != null:
return clearFilters(_that);case SelectInvoiceEvent() when selectInvoice != null:
return selectInvoice(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FetchInvoicesEvent value)  fetchInvoices,required TResult Function( FilterByDateEvent value)  filterByDate,required TResult Function( FilterByStatusEvent value)  filterByStatus,required TResult Function( ClearFiltersEvent value)  clearFilters,required TResult Function( SelectInvoiceEvent value)  selectInvoice,}){
final _that = this;
switch (_that) {
case FetchInvoicesEvent():
return fetchInvoices(_that);case FilterByDateEvent():
return filterByDate(_that);case FilterByStatusEvent():
return filterByStatus(_that);case ClearFiltersEvent():
return clearFilters(_that);case SelectInvoiceEvent():
return selectInvoice(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FetchInvoicesEvent value)?  fetchInvoices,TResult? Function( FilterByDateEvent value)?  filterByDate,TResult? Function( FilterByStatusEvent value)?  filterByStatus,TResult? Function( ClearFiltersEvent value)?  clearFilters,TResult? Function( SelectInvoiceEvent value)?  selectInvoice,}){
final _that = this;
switch (_that) {
case FetchInvoicesEvent() when fetchInvoices != null:
return fetchInvoices(_that);case FilterByDateEvent() when filterByDate != null:
return filterByDate(_that);case FilterByStatusEvent() when filterByStatus != null:
return filterByStatus(_that);case ClearFiltersEvent() when clearFilters != null:
return clearFilters(_that);case SelectInvoiceEvent() when selectInvoice != null:
return selectInvoice(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  fetchInvoices,TResult Function( DateTimeRange dateRange)?  filterByDate,TResult Function( List<InvoiceStatus> statuses)?  filterByStatus,TResult Function()?  clearFilters,TResult Function( String invoiceId)?  selectInvoice,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FetchInvoicesEvent() when fetchInvoices != null:
return fetchInvoices();case FilterByDateEvent() when filterByDate != null:
return filterByDate(_that.dateRange);case FilterByStatusEvent() when filterByStatus != null:
return filterByStatus(_that.statuses);case ClearFiltersEvent() when clearFilters != null:
return clearFilters();case SelectInvoiceEvent() when selectInvoice != null:
return selectInvoice(_that.invoiceId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  fetchInvoices,required TResult Function( DateTimeRange dateRange)  filterByDate,required TResult Function( List<InvoiceStatus> statuses)  filterByStatus,required TResult Function()  clearFilters,required TResult Function( String invoiceId)  selectInvoice,}) {final _that = this;
switch (_that) {
case FetchInvoicesEvent():
return fetchInvoices();case FilterByDateEvent():
return filterByDate(_that.dateRange);case FilterByStatusEvent():
return filterByStatus(_that.statuses);case ClearFiltersEvent():
return clearFilters();case SelectInvoiceEvent():
return selectInvoice(_that.invoiceId);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  fetchInvoices,TResult? Function( DateTimeRange dateRange)?  filterByDate,TResult? Function( List<InvoiceStatus> statuses)?  filterByStatus,TResult? Function()?  clearFilters,TResult? Function( String invoiceId)?  selectInvoice,}) {final _that = this;
switch (_that) {
case FetchInvoicesEvent() when fetchInvoices != null:
return fetchInvoices();case FilterByDateEvent() when filterByDate != null:
return filterByDate(_that.dateRange);case FilterByStatusEvent() when filterByStatus != null:
return filterByStatus(_that.statuses);case ClearFiltersEvent() when clearFilters != null:
return clearFilters();case SelectInvoiceEvent() when selectInvoice != null:
return selectInvoice(_that.invoiceId);case _:
  return null;

}
}

}

/// @nodoc


class FetchInvoicesEvent implements InvoiceListEvent {
  const FetchInvoicesEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FetchInvoicesEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceListEvent.fetchInvoices()';
}


}




/// @nodoc


class FilterByDateEvent implements InvoiceListEvent {
  const FilterByDateEvent(this.dateRange);
  

 final  DateTimeRange dateRange;

/// Create a copy of InvoiceListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilterByDateEventCopyWith<FilterByDateEvent> get copyWith => _$FilterByDateEventCopyWithImpl<FilterByDateEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FilterByDateEvent&&(identical(other.dateRange, dateRange) || other.dateRange == dateRange));
}


@override
int get hashCode => Object.hash(runtimeType,dateRange);

@override
String toString() {
  return 'InvoiceListEvent.filterByDate(dateRange: $dateRange)';
}


}

/// @nodoc
abstract mixin class $FilterByDateEventCopyWith<$Res> implements $InvoiceListEventCopyWith<$Res> {
  factory $FilterByDateEventCopyWith(FilterByDateEvent value, $Res Function(FilterByDateEvent) _then) = _$FilterByDateEventCopyWithImpl;
@useResult
$Res call({
 DateTimeRange dateRange
});




}
/// @nodoc
class _$FilterByDateEventCopyWithImpl<$Res>
    implements $FilterByDateEventCopyWith<$Res> {
  _$FilterByDateEventCopyWithImpl(this._self, this._then);

  final FilterByDateEvent _self;
  final $Res Function(FilterByDateEvent) _then;

/// Create a copy of InvoiceListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? dateRange = null,}) {
  return _then(FilterByDateEvent(
null == dateRange ? _self.dateRange : dateRange // ignore: cast_nullable_to_non_nullable
as DateTimeRange,
  ));
}


}

/// @nodoc


class FilterByStatusEvent implements InvoiceListEvent {
  const FilterByStatusEvent(final  List<InvoiceStatus> statuses): _statuses = statuses;
  

 final  List<InvoiceStatus> _statuses;
 List<InvoiceStatus> get statuses {
  if (_statuses is EqualUnmodifiableListView) return _statuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_statuses);
}


/// Create a copy of InvoiceListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FilterByStatusEventCopyWith<FilterByStatusEvent> get copyWith => _$FilterByStatusEventCopyWithImpl<FilterByStatusEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FilterByStatusEvent&&const DeepCollectionEquality().equals(other._statuses, _statuses));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_statuses));

@override
String toString() {
  return 'InvoiceListEvent.filterByStatus(statuses: $statuses)';
}


}

/// @nodoc
abstract mixin class $FilterByStatusEventCopyWith<$Res> implements $InvoiceListEventCopyWith<$Res> {
  factory $FilterByStatusEventCopyWith(FilterByStatusEvent value, $Res Function(FilterByStatusEvent) _then) = _$FilterByStatusEventCopyWithImpl;
@useResult
$Res call({
 List<InvoiceStatus> statuses
});




}
/// @nodoc
class _$FilterByStatusEventCopyWithImpl<$Res>
    implements $FilterByStatusEventCopyWith<$Res> {
  _$FilterByStatusEventCopyWithImpl(this._self, this._then);

  final FilterByStatusEvent _self;
  final $Res Function(FilterByStatusEvent) _then;

/// Create a copy of InvoiceListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? statuses = null,}) {
  return _then(FilterByStatusEvent(
null == statuses ? _self._statuses : statuses // ignore: cast_nullable_to_non_nullable
as List<InvoiceStatus>,
  ));
}


}

/// @nodoc


class ClearFiltersEvent implements InvoiceListEvent {
  const ClearFiltersEvent();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ClearFiltersEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'InvoiceListEvent.clearFilters()';
}


}




/// @nodoc


class SelectInvoiceEvent implements InvoiceListEvent {
  const SelectInvoiceEvent(this.invoiceId);
  

 final  String invoiceId;

/// Create a copy of InvoiceListEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SelectInvoiceEventCopyWith<SelectInvoiceEvent> get copyWith => _$SelectInvoiceEventCopyWithImpl<SelectInvoiceEvent>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SelectInvoiceEvent&&(identical(other.invoiceId, invoiceId) || other.invoiceId == invoiceId));
}


@override
int get hashCode => Object.hash(runtimeType,invoiceId);

@override
String toString() {
  return 'InvoiceListEvent.selectInvoice(invoiceId: $invoiceId)';
}


}

/// @nodoc
abstract mixin class $SelectInvoiceEventCopyWith<$Res> implements $InvoiceListEventCopyWith<$Res> {
  factory $SelectInvoiceEventCopyWith(SelectInvoiceEvent value, $Res Function(SelectInvoiceEvent) _then) = _$SelectInvoiceEventCopyWithImpl;
@useResult
$Res call({
 String invoiceId
});




}
/// @nodoc
class _$SelectInvoiceEventCopyWithImpl<$Res>
    implements $SelectInvoiceEventCopyWith<$Res> {
  _$SelectInvoiceEventCopyWithImpl(this._self, this._then);

  final SelectInvoiceEvent _self;
  final $Res Function(SelectInvoiceEvent) _then;

/// Create a copy of InvoiceListEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? invoiceId = null,}) {
  return _then(SelectInvoiceEvent(
null == invoiceId ? _self.invoiceId : invoiceId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
