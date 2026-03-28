import 'package:formz/formz.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';

/// Optional field — empty value is always valid.
class EmailInput extends FormzInput<String, EmailValidationError> {
  const EmailInput.pure() : super.pure('');
  const EmailInput.dirty(super.value) : super.dirty();

  @override
  EmailValidationError? validator(String value) {
    if (value.trim().isEmpty) return null;
    return Email.create(value).fold(
      (f) => f.code as EmailValidationError,
      (_) => null,
    );
  }
}
