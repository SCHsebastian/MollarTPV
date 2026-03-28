import 'package:formz/formz.dart';
import 'package:mollar_core/mollar_core.dart';

class NifInput extends FormzInput<String, SpanishTaxIdValidationError> {
  const NifInput.pure() : super.pure('');
  const NifInput.dirty(super.value) : super.dirty();

  @override
  SpanishTaxIdValidationError? validator(String value) =>
      SpanishTaxId.parse(value).fold(
        (f) => f.code as SpanishTaxIdValidationError,
        (_) => null,
      );
}
