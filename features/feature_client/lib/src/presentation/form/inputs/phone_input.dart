import 'package:formz/formz.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';

/// Optional field — empty value is always valid.
class PhoneInput extends FormzInput<String, PhoneNumberValidationError> {
  const PhoneInput.pure() : super.pure('');
  const PhoneInput.dirty(super.value) : super.dirty();

  @override
  PhoneNumberValidationError? validator(String value) {
    if (value.trim().isEmpty) return null;
    return PhoneNumber.create(value).fold(
      (f) => f.code as PhoneNumberValidationError,
      (_) => null,
    );
  }
}
