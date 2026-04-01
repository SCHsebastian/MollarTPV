import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'complement_name.freezed.dart';

enum ComplementNameValidationError { empty }

/// Nombre del complemento — non-empty, trimmed.
@freezed
abstract class ComplementName with _$ComplementName {
  /// Private constructor — forces use of [create] factory.
  const factory ComplementName._(String value) = _ComplementName;

  /// Smart constructor: validates that [raw] is non-empty after trimming.
  static Either<ValidationFailure, ComplementName> create(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const Left(
        ValidationFailure(ComplementNameValidationError.empty),
      );
    }
    return Right(ComplementName._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  /// Throws if invalid — use only when data is already validated.
  static ComplementName fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
