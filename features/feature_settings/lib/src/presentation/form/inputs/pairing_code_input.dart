import 'package:formz/formz.dart';
import 'package:mollar_device_domain/mollar_device_domain.dart';

class PairingCodeInput extends FormzInput<String, PairingCodeValidationError> {
  const PairingCodeInput.pure() : super.pure('');
  const PairingCodeInput.dirty(super.value) : super.dirty();

  @override
  PairingCodeValidationError? validator(String value) {
    if (isPure) return null;
    return PairingCode.create(value).fold(
      (f) => f.code as PairingCodeValidationError,
      (_) => null,
    );
  }
}
