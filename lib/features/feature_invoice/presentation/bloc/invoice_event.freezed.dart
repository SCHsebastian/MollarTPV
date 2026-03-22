// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invoice_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InvoiceEvent {

 List<InvoiceLineItem> get lineItems;
/// Create a copy of InvoiceEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceEventCopyWith<InvoiceEvent> get copyWith => _$InvoiceEventCopyWithImpl<InvoiceEvent>(this as InvoiceEvent, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceEvent&&const DeepCollectionEquality().equals(other.lineItems, lineItems));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(lineItems));

@override
String toString() {
  return 'InvoiceEvent(lineItems: $lineItems)';
}


}

/// @nodoc
abstract mixin class $InvoiceEventCopyWith<$Res>  {
  factory $InvoiceEventCopyWith(InvoiceEvent value, $Res Function(InvoiceEvent) _then) = _$InvoiceEventCopyWithImpl;
@useResult
$Res call({
 List<InvoiceLineItem> lineItems
});




}
/// @nodoc
class _$InvoiceEventCopyWithImpl<$Res>
    implements $InvoiceEventCopyWith<$Res> {
  _$InvoiceEventCopyWithImpl(this._self, this._then);

  final InvoiceEvent _self;
  final $Res Function(InvoiceEvent) _then;

/// Create a copy of InvoiceEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lineItems = null,}) {
  return _then(_self.copyWith(
lineItems: null == lineItems ? _self.lineItems : lineItems // ignore: cast_nullable_to_non_nullable
as List<InvoiceLineItem>,
  ));
}

}


/// Adds pattern-matching-related methods to [InvoiceEvent].
extension InvoiceEventPatterns on InvoiceEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InvoiceIssuePressed value)?  issuePressed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InvoiceIssuePressed() when issuePressed != null:
return issuePressed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InvoiceIssuePressed value)  issuePressed,}){
final _that = this;
switch (_that) {
case InvoiceIssuePressed():
return issuePressed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InvoiceIssuePressed value)?  issuePressed,}){
final _that = this;
switch (_that) {
case InvoiceIssuePressed() when issuePressed != null:
return issuePressed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( List<InvoiceLineItem> lineItems)?  issuePressed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InvoiceIssuePressed() when issuePressed != null:
return issuePressed(_that.lineItems);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( List<InvoiceLineItem> lineItems)  issuePressed,}) {final _that = this;
switch (_that) {
case InvoiceIssuePressed():
return issuePressed(_that.lineItems);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( List<InvoiceLineItem> lineItems)?  issuePressed,}) {final _that = this;
switch (_that) {
case InvoiceIssuePressed() when issuePressed != null:
return issuePressed(_that.lineItems);case _:
  return null;

}
}

}

/// @nodoc


class InvoiceIssuePressed implements InvoiceEvent {
  const InvoiceIssuePressed({required final  List<InvoiceLineItem> lineItems}): _lineItems = lineItems;
  

 final  List<InvoiceLineItem> _lineItems;
@override List<InvoiceLineItem> get lineItems {
  if (_lineItems is EqualUnmodifiableListView) return _lineItems;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lineItems);
}


/// Create a copy of InvoiceEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceIssuePressedCopyWith<InvoiceIssuePressed> get copyWith => _$InvoiceIssuePressedCopyWithImpl<InvoiceIssuePressed>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceIssuePressed&&const DeepCollectionEquality().equals(other._lineItems, _lineItems));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_lineItems));

@override
String toString() {
  return 'InvoiceEvent.issuePressed(lineItems: $lineItems)';
}


}

/// @nodoc
abstract mixin class $InvoiceIssuePressedCopyWith<$Res> implements $InvoiceEventCopyWith<$Res> {
  factory $InvoiceIssuePressedCopyWith(InvoiceIssuePressed value, $Res Function(InvoiceIssuePressed) _then) = _$InvoiceIssuePressedCopyWithImpl;
@override @useResult
$Res call({
 List<InvoiceLineItem> lineItems
});




}
/// @nodoc
class _$InvoiceIssuePressedCopyWithImpl<$Res>
    implements $InvoiceIssuePressedCopyWith<$Res> {
  _$InvoiceIssuePressedCopyWithImpl(this._self, this._then);

  final InvoiceIssuePressed _self;
  final $Res Function(InvoiceIssuePressed) _then;

/// Create a copy of InvoiceEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lineItems = null,}) {
  return _then(InvoiceIssuePressed(
lineItems: null == lineItems ? _self._lineItems : lineItems // ignore: cast_nullable_to_non_nullable
as List<InvoiceLineItem>,
  ));
}


}

// dart format on
