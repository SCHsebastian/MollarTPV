import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'device_name.freezed.dart';

enum DeviceNameValidationError { empty }

/// Nombre del dispositivo — non-empty, trimmed.
@freezed
abstract class DeviceName with _$DeviceName {
  /// Private constructor — forces use of [create] factory.
  const factory DeviceName._(String value) = _DeviceName;

  /// Smart constructor: validates that [raw] is non-empty after trimming.
  static Either<ValidationFailure, DeviceName> create(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return const Left(
        ValidationFailure(DeviceNameValidationError.empty),
      );
    }
    return Right(DeviceName._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  /// Throws if invalid — use only when data is already validated.
  static DeviceName fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
