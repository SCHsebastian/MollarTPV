import 'package:feature_client/src/presentation/utils/failure_l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

class MockL10n extends Mock implements AppLocalizations {}

void main() {
  late MockL10n l10n;

  setUp(() {
    l10n = MockL10n();
    when(() => l10n.errorGeneric).thenReturn('Unexpected error');
    when(() => l10n.errorClientNameEmpty).thenReturn('Name is required');
    when(() => l10n.errorEmailEmpty).thenReturn('Email is required');
    when(() => l10n.errorEmailInvalidFormat).thenReturn('Invalid email format');
    when(() => l10n.errorPhoneEmpty).thenReturn('Phone is required');
    when(() => l10n.errorPhoneInvalidFormat)
        .thenReturn('Invalid Spanish phone');
    when(() => l10n.errorTaxIdEmpty).thenReturn('Tax ID is required');
    when(() => l10n.errorTaxIdInvalidNif).thenReturn('Invalid NIF');
    when(() => l10n.errorTaxIdInvalidNie).thenReturn('Invalid NIE');
    when(() => l10n.errorTaxIdInvalidCif).thenReturn('Invalid CIF');
  });

  group('FailureL10n.toLocalizedMessage', () {
    test('non-ValidationFailure returns errorGeneric', () {
      expect(
        const CacheFailure('db error').toLocalizedMessage(l10n),
        'Unexpected error',
      );
    });

    test('ClientNameValidationError.empty → errorClientNameEmpty', () {
      expect(
        const ValidationFailure(ClientNameValidationError.empty)
            .toLocalizedMessage(l10n),
        'Name is required',
      );
    });

    test('EmailValidationError.empty → errorEmailEmpty', () {
      expect(
        const ValidationFailure(EmailValidationError.empty)
            .toLocalizedMessage(l10n),
        'Email is required',
      );
    });

    test('EmailValidationError.invalidFormat → errorEmailInvalidFormat', () {
      expect(
        const ValidationFailure(EmailValidationError.invalidFormat)
            .toLocalizedMessage(l10n),
        'Invalid email format',
      );
    });

    test('PhoneNumberValidationError.empty → errorPhoneEmpty', () {
      expect(
        const ValidationFailure(PhoneNumberValidationError.empty)
            .toLocalizedMessage(l10n),
        'Phone is required',
      );
    });

    test(
        'PhoneNumberValidationError.invalidFormat → errorPhoneInvalidFormat',
        () {
      expect(
        const ValidationFailure(PhoneNumberValidationError.invalidFormat)
            .toLocalizedMessage(l10n),
        'Invalid Spanish phone',
      );
    });

    test('SpanishTaxIdValidationError.empty → errorTaxIdEmpty', () {
      expect(
        const ValidationFailure(SpanishTaxIdValidationError.empty)
            .toLocalizedMessage(l10n),
        'Tax ID is required',
      );
    });

    test('SpanishTaxIdValidationError.invalidNif → errorTaxIdInvalidNif', () {
      expect(
        const ValidationFailure(SpanishTaxIdValidationError.invalidNif)
            .toLocalizedMessage(l10n),
        'Invalid NIF',
      );
    });

    test('SpanishTaxIdValidationError.invalidNie → errorTaxIdInvalidNie', () {
      expect(
        const ValidationFailure(SpanishTaxIdValidationError.invalidNie)
            .toLocalizedMessage(l10n),
        'Invalid NIE',
      );
    });

    test('SpanishTaxIdValidationError.invalidCif → errorTaxIdInvalidCif', () {
      expect(
        const ValidationFailure(SpanishTaxIdValidationError.invalidCif)
            .toLocalizedMessage(l10n),
        'Invalid CIF',
      );
    });

    test('unknown code (no mapping in this feature) falls back to code.name',
        () {
      // MoneyValidationError is defined in mollar_core but has no entry in
      // feature_client's extension — it falls through to `return code.name`.
      expect(
        const ValidationFailure(MoneyValidationError.negative)
            .toLocalizedMessage(l10n),
        'negative',
      );
    });
  });
}
