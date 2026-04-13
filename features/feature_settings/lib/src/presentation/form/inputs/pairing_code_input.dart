import 'package:formz/formz.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

class PairingCodeInput extends FormzInput<String, PairingCodeValidationError> {
  const PairingCodeInput.pure() : super.pure('');
  const PairingCodeInput.dirty(super.value) : super.dirty();

  @override
  PairingCodeValidationError? validator(String value) {
    // Empty values are valid for pure/untouched inputs; validate non-empty dirty values.
    if (value.isEmpty) return null;
    return PairingCode.create(value).fold(
      (f) => f.code as PairingCodeValidationError,
      (_) => null,
    );
  }
}
