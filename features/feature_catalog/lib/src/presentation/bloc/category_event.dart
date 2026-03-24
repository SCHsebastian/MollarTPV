import 'package:freezed_annotation/freezed_annotation.dart';

part 'category_event.freezed.dart';

@freezed
sealed class CategoryEvent with _$CategoryEvent {
  const factory CategoryEvent.loadRequested() = CategoriesLoadRequested;

  const factory CategoryEvent.createRequested({
    required String name,
    required int color,
    String? imagePath,
  }) = CategoryCreateRequested;

  const factory CategoryEvent.updateRequested({
    required String id,
    required String name,
    required int color,
    String? imagePath,
  }) = CategoryUpdateRequested;

  const factory CategoryEvent.deleteRequested({
    required String categoryId,
    required bool deleteProducts,
  }) = CategoryDeleteRequested;
}
