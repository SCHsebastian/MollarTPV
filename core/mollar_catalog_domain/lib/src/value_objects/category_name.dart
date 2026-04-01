import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'category_name.freezed.dart';

enum CategoryNameValidationError { empty }

/// Nombre de la categoría — non-empty, trimmed.
@freezed
abstract class CategoryName with _$CategoryName {
  /// Private constructor — forces use of [create] factory.
  const factory CategoryName._(String value) = _CategoryName;

  /// Smart constructor: validates that [raw] is non-empty after trimming.
  static Either<ValidationFailure, CategoryName> create(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure(CategoryNameValidationError.empty));
    }
    return Right(CategoryName._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  /// Throws if invalid — use only when data is already validated.
  static CategoryName fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
