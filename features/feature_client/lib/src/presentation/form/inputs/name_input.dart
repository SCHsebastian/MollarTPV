import 'package:formz/formz.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';

class NameInput extends FormzInput<String, ClientNameValidationError> {
  const NameInput.pure() : super.pure('');
  const NameInput.dirty(super.value) : super.dirty();

  @override
  ClientNameValidationError? validator(String value) =>
      ClientName.create(value).fold(
        (f) => f.code as ClientNameValidationError,
        (_) => null,
      );
}
