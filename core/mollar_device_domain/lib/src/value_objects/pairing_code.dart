import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'pairing_code.freezed.dart';

enum PairingCodeValidationError { invalidFormat }

/// 6-digit pairing code for device synchronization.
@freezed
abstract class PairingCode with _$PairingCode {
  /// Private constructor — forces use of [create] factory.
  const factory PairingCode._(String value) = _PairingCode;

  /// Smart constructor: validates that [raw] is exactly 6 digits.
  static Either<ValidationFailure, PairingCode> create(String raw) {
    if (!RegExp(r'^\d{6}$').hasMatch(raw)) {
      return const Left(
        ValidationFailure(PairingCodeValidationError.invalidFormat),
      );
    }
    return Right(PairingCode._(raw));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  /// Throws if invalid — use only when data is already validated.
  static PairingCode fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));
}
