import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'phone_number.freezed.dart';

enum PhoneNumberValidationError { empty, invalidFormat }

/// Teléfono — validated Spanish phone number, trimmed.
@freezed
abstract class PhoneNumber with _$PhoneNumber {
  /// Private constructor — forces use of [create] factory.
  const factory PhoneNumber._(String value) = _PhoneNumber;

  /// Smart constructor: validates Spanish phone format after stripping spaces.
  static Either<ValidationFailure, PhoneNumber> create(String raw) {
    final trimmed = raw.trim().replaceAll(' ', '');
    if (trimmed.isEmpty) {
      return const Left(ValidationFailure(PhoneNumberValidationError.empty));
    }
    if (!_spanishPhoneRegex.hasMatch(trimmed)) {
      return const Left(
        ValidationFailure(PhoneNumberValidationError.invalidFormat),
      );
    }
    return Right(PhoneNumber._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  static PhoneNumber fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));

  // Spanish phone: optional +34 prefix, then 9 digits starting with 6, 7, 8,
  // or 9.
  static final _spanishPhoneRegex = RegExp(r'^(?:\+34)?[6-9]\d{8}$');
}
