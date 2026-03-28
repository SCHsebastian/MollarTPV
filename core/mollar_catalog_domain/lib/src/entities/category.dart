import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';

/// Domain entity representing a product category in the catalog.
///
/// Categories provide color-coded grouping for the POS sales grid.
/// The [color] field stores an ARGB hex value (Flutter's Color.value).
@freezed
abstract class Category with _$Category {
  const factory Category({
    required String id,
    required String name,
    required int color,
    String? imagePath,
  }) = _Category;

  const Category._();
}
