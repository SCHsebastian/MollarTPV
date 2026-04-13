import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'device_id.freezed.dart';

enum DeviceIdValidationError { empty }

/// Identificador de dispositivo — non-empty string.
@freezed
abstract class DeviceId with _$DeviceId {
  /// Private constructor — forces use of [create] factory.
  const factory DeviceId._(String value) = _DeviceId;

  /// Smart constructor: validates that [raw] is non-empty after trimming.
  static Either<ValidationFailure, DeviceId> create(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const Left(
        ValidationFailure(DeviceIdValidationError.empty),
      );
    }
    return Right(DeviceId._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  /// Throws if invalid — use only when data is already validated.
  static DeviceId fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
