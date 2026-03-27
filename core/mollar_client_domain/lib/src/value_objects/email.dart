import 'package:fpdart/fpdart.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';

part 'email.freezed.dart';

/// Correo electrónico — validated, trimmed, lowercased.
@freezed
abstract class Email with _$Email {
  /// Private constructor — forces use of [create] factory.
  const factory Email._(String value) = _Email;

  /// Smart constructor: validates email format, trims, and lowercases.
  static Either<ValidationFailure, Email> create(String raw) {
    final trimmed = raw.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return const Left(
        ValidationFailure('El correo electrónico no puede estar vacío'),
      );
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return const Left(
        ValidationFailure('Formato de correo electrónico no válido'),
      );
    }
    return Right(Email._(trimmed));
  }

  /// Unsafe constructor for internal/trusted use (e.g., reading from DB).
  static Email fromTrusted(String value) =>
      create(value).getOrElse((f) => throw StateError(f.message));

  static final _emailRegex = RegExp(r'^[\w.\-]+@[\w.\-]+\.\w+$');
}
