// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'category_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CategoryEvent {





@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CategoryEvent()';
}


}

/// @nodoc
class $CategoryEventCopyWith<$Res>  {
$CategoryEventCopyWith(CategoryEvent _, $Res Function(CategoryEvent) __);
}


/// Adds pattern-matching-related methods to [CategoryEvent].
extension CategoryEventPatterns on CategoryEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CategoriesLoadRequested value)?  loadRequested,TResult Function( CategoryCreateRequested value)?  createRequested,TResult Function( CategoryUpdateRequested value)?  updateRequested,TResult Function( CategoryDeleteRequested value)?  deleteRequested,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CategoriesLoadRequested() when loadRequested != null:
return loadRequested(_that);case CategoryCreateRequested() when createRequested != null:
return createRequested(_that);case CategoryUpdateRequested() when updateRequested != null:
return updateRequested(_that);case CategoryDeleteRequested() when deleteRequested != null:
return deleteRequested(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CategoriesLoadRequested value)  loadRequested,required TResult Function( CategoryCreateRequested value)  createRequested,required TResult Function( CategoryUpdateRequested value)  updateRequested,required TResult Function( CategoryDeleteRequested value)  deleteRequested,}){
final _that = this;
switch (_that) {
case CategoriesLoadRequested():
return loadRequested(_that);case CategoryCreateRequested():
return createRequested(_that);case CategoryUpdateRequested():
return updateRequested(_that);case CategoryDeleteRequested():
return deleteRequested(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CategoriesLoadRequested value)?  loadRequested,TResult? Function( CategoryCreateRequested value)?  createRequested,TResult? Function( CategoryUpdateRequested value)?  updateRequested,TResult? Function( CategoryDeleteRequested value)?  deleteRequested,}){
final _that = this;
switch (_that) {
case CategoriesLoadRequested() when loadRequested != null:
return loadRequested(_that);case CategoryCreateRequested() when createRequested != null:
return createRequested(_that);case CategoryUpdateRequested() when updateRequested != null:
return updateRequested(_that);case CategoryDeleteRequested() when deleteRequested != null:
return deleteRequested(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loadRequested,TResult Function( String name,  int color,  String? imagePath)?  createRequested,TResult Function( String id,  String name,  int color,  String? imagePath)?  updateRequested,TResult Function( String categoryId,  bool deleteProducts)?  deleteRequested,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CategoriesLoadRequested() when loadRequested != null:
return loadRequested();case CategoryCreateRequested() when createRequested != null:
return createRequested(_that.name,_that.color,_that.imagePath);case CategoryUpdateRequested() when updateRequested != null:
return updateRequested(_that.id,_that.name,_that.color,_that.imagePath);case CategoryDeleteRequested() when deleteRequested != null:
return deleteRequested(_that.categoryId,_that.deleteProducts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loadRequested,required TResult Function( String name,  int color,  String? imagePath)  createRequested,required TResult Function( String id,  String name,  int color,  String? imagePath)  updateRequested,required TResult Function( String categoryId,  bool deleteProducts)  deleteRequested,}) {final _that = this;
switch (_that) {
case CategoriesLoadRequested():
return loadRequested();case CategoryCreateRequested():
return createRequested(_that.name,_that.color,_that.imagePath);case CategoryUpdateRequested():
return updateRequested(_that.id,_that.name,_that.color,_that.imagePath);case CategoryDeleteRequested():
return deleteRequested(_that.categoryId,_that.deleteProducts);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loadRequested,TResult? Function( String name,  int color,  String? imagePath)?  createRequested,TResult? Function( String id,  String name,  int color,  String? imagePath)?  updateRequested,TResult? Function( String categoryId,  bool deleteProducts)?  deleteRequested,}) {final _that = this;
switch (_that) {
case CategoriesLoadRequested() when loadRequested != null:
return loadRequested();case CategoryCreateRequested() when createRequested != null:
return createRequested(_that.name,_that.color,_that.imagePath);case CategoryUpdateRequested() when updateRequested != null:
return updateRequested(_that.id,_that.name,_that.color,_that.imagePath);case CategoryDeleteRequested() when deleteRequested != null:
return deleteRequested(_that.categoryId,_that.deleteProducts);case _:
  return null;

}
}

}

/// @nodoc


class CategoriesLoadRequested implements CategoryEvent {
  const CategoriesLoadRequested();
  






@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoriesLoadRequested);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
  return 'CategoryEvent.loadRequested()';
}


}




/// @nodoc


class CategoryCreateRequested implements CategoryEvent {
  const CategoryCreateRequested({required this.name, required this.color, this.imagePath});
  

 final  String name;
 final  int color;
 final  String? imagePath;

/// Create a copy of CategoryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryCreateRequestedCopyWith<CategoryCreateRequested> get copyWith => _$CategoryCreateRequestedCopyWithImpl<CategoryCreateRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryCreateRequested&&(identical(other.name, name) || other.name == name)&&(identical(other.color, color) || other.color == color)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath));
}


@override
int get hashCode => Object.hash(runtimeType,name,color,imagePath);

@override
String toString() {
  return 'CategoryEvent.createRequested(name: $name, color: $color, imagePath: $imagePath)';
}


}

/// @nodoc
abstract mixin class $CategoryCreateRequestedCopyWith<$Res> implements $CategoryEventCopyWith<$Res> {
  factory $CategoryCreateRequestedCopyWith(CategoryCreateRequested value, $Res Function(CategoryCreateRequested) _then) = _$CategoryCreateRequestedCopyWithImpl;
@useResult
$Res call({
 String name, int color, String? imagePath
});




}
/// @nodoc
class _$CategoryCreateRequestedCopyWithImpl<$Res>
    implements $CategoryCreateRequestedCopyWith<$Res> {
  _$CategoryCreateRequestedCopyWithImpl(this._self, this._then);

  final CategoryCreateRequested _self;
  final $Res Function(CategoryCreateRequested) _then;

/// Create a copy of CategoryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? color = null,Object? imagePath = freezed,}) {
  return _then(CategoryCreateRequested(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class CategoryUpdateRequested implements CategoryEvent {
  const CategoryUpdateRequested({required this.id, required this.name, required this.color, this.imagePath});
  

 final  String id;
 final  String name;
 final  int color;
 final  String? imagePath;

/// Create a copy of CategoryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryUpdateRequestedCopyWith<CategoryUpdateRequested> get copyWith => _$CategoryUpdateRequestedCopyWithImpl<CategoryUpdateRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryUpdateRequested&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.color, color) || other.color == color)&&(identical(other.imagePath, imagePath) || other.imagePath == imagePath));
}


@override
int get hashCode => Object.hash(runtimeType,id,name,color,imagePath);

@override
String toString() {
  return 'CategoryEvent.updateRequested(id: $id, name: $name, color: $color, imagePath: $imagePath)';
}


}

/// @nodoc
abstract mixin class $CategoryUpdateRequestedCopyWith<$Res> implements $CategoryEventCopyWith<$Res> {
  factory $CategoryUpdateRequestedCopyWith(CategoryUpdateRequested value, $Res Function(CategoryUpdateRequested) _then) = _$CategoryUpdateRequestedCopyWithImpl;
@useResult
$Res call({
 String id, String name, int color, String? imagePath
});




}
/// @nodoc
class _$CategoryUpdateRequestedCopyWithImpl<$Res>
    implements $CategoryUpdateRequestedCopyWith<$Res> {
  _$CategoryUpdateRequestedCopyWithImpl(this._self, this._then);

  final CategoryUpdateRequested _self;
  final $Res Function(CategoryUpdateRequested) _then;

/// Create a copy of CategoryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? color = null,Object? imagePath = freezed,}) {
  return _then(CategoryUpdateRequested(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as int,imagePath: freezed == imagePath ? _self.imagePath : imagePath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class CategoryDeleteRequested implements CategoryEvent {
  const CategoryDeleteRequested({required this.categoryId, required this.deleteProducts});
  

 final  String categoryId;
 final  bool deleteProducts;

/// Create a copy of CategoryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryDeleteRequestedCopyWith<CategoryDeleteRequested> get copyWith => _$CategoryDeleteRequestedCopyWithImpl<CategoryDeleteRequested>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryDeleteRequested&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.deleteProducts, deleteProducts) || other.deleteProducts == deleteProducts));
}


@override
int get hashCode => Object.hash(runtimeType,categoryId,deleteProducts);

@override
String toString() {
  return 'CategoryEvent.deleteRequested(categoryId: $categoryId, deleteProducts: $deleteProducts)';
}


}

/// @nodoc
abstract mixin class $CategoryDeleteRequestedCopyWith<$Res> implements $CategoryEventCopyWith<$Res> {
  factory $CategoryDeleteRequestedCopyWith(CategoryDeleteRequested value, $Res Function(CategoryDeleteRequested) _then) = _$CategoryDeleteRequestedCopyWithImpl;
@useResult
$Res call({
 String categoryId, bool deleteProducts
});




}
/// @nodoc
class _$CategoryDeleteRequestedCopyWithImpl<$Res>
    implements $CategoryDeleteRequestedCopyWith<$Res> {
  _$CategoryDeleteRequestedCopyWithImpl(this._self, this._then);

  final CategoryDeleteRequested _self;
  final $Res Function(CategoryDeleteRequested) _then;

/// Create a copy of CategoryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? categoryId = null,Object? deleteProducts = null,}) {
  return _then(CategoryDeleteRequested(
categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,deleteProducts: null == deleteProducts ? _self.deleteProducts : deleteProducts // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
