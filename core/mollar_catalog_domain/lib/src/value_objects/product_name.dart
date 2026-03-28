import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'product_name.freezed.dart';

enum ProductNameValidationError { empty }

/// Nombre del producto — non-empty, trimmed.
@freezed
abstract class ProductName with _$ProductName {
  /// Private constructor — forces use of [create] factory.
  const factory ProductName._(String value) = _ProductName;

  /// Smart constructor: validates that [raw] is non-empty after trimming.
  static Either<ValidationFailure, ProductName> create(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure(ProductNameValidationError.empty));
    }
    return Right(ProductName._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  /// Throws if invalid — use only when data is already validated.
  static ProductName fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
