import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'client_name.freezed.dart';

enum ClientNameValidationError { empty }

/// Nombre del cliente — non-empty, trimmed.
@freezed
abstract class ClientName with _$ClientName {
  /// Private constructor — forces use of [create] factory.
  const factory ClientName._(String value) = _ClientName;

  /// Smart constructor: validates that [raw] is non-empty after trimming.
  static Either<ValidationFailure, ClientName> create(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure(ClientNameValidationError.empty));
    }
    return Right(ClientName._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  /// Throws if invalid — use only when data is already validated.
  static ClientName fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
