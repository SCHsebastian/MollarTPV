import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('BusinessConfig', () {
    late SpanishTaxId nif;

    setUp(() {
      nif = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
    });

    test('can be constructed with required fields', () {
      final config = BusinessConfig(
        nif: nif,
        nombreRazon: 'Peluquería Mollar S.L.',
        street: 'Calle Mayor 1',
        postalCode: '46001',
        city: 'Valencia',
        province: Province.fromCode('46')!,
        invoiceSeriesPrefix: InvoiceSeries.fromTrusted('A'),
        installationNumber: '001',
        softwareId: 'MOLLAR-TPV',
        softwareVersion: '1.0.0',
      );

      expect(config.nif, nif);
      expect(config.nombreRazon, 'Peluquería Mollar S.L.');
      expect(config.invoiceSeriesPrefix, InvoiceSeries.fromTrusted('A'));
      expect(config.countryCode, 'ES'); // default
      expect(config.softwareName, 'Mollar TPV'); // default
      expect(config.nombreComercial, isNull); // optional
    });

    test('copyWith produces updated instance', () {
      final config = BusinessConfig(
        nif: nif,
        nombreRazon: 'Original',
        street: 'Calle Mayor 1',
        postalCode: '46001',
        city: 'Valencia',
        province: Province.fromCode('46')!,
        invoiceSeriesPrefix: InvoiceSeries.fromTrusted('A'),
        installationNumber: '001',
        softwareId: 'MOLLAR-TPV',
        softwareVersion: '1.0.0',
      );

      final updated = config.copyWith(nombreRazon: 'Updated');
      expect(updated.nombreRazon, 'Updated');
      expect(updated.nif, nif); // unchanged
    });

    group('isComplete', () {
      BusinessConfig _completeConfig() => BusinessConfig(
            nif: nif,
            nombreRazon: 'Peluquería Mollar S.L.',
            street: 'Calle Mayor 1',
            postalCode: '46001',
            city: 'Valencia',
            province: Province.fromCode('46')!,
            invoiceSeriesPrefix: InvoiceSeries.fromTrusted('A'),
            installationNumber: '001',
            softwareId: 'MOLLAR-TPV',
            softwareVersion: '1.0.0',
          );

      test('returns true when all required fields are populated', () {
        expect(_completeConfig().isComplete, isTrue);
      });

      test('returns false when nombreRazon is empty', () {
        expect(
          _completeConfig().copyWith(nombreRazon: '').isComplete,
          isFalse,
        );
      });

      test('returns false when street is whitespace-only', () {
        expect(
          _completeConfig().copyWith(street: '  ').isComplete,
          isFalse,
        );
      });

      test('returns false when postalCode is empty', () {
        expect(
          _completeConfig().copyWith(postalCode: '').isComplete,
          isFalse,
        );
      });

      test('returns false when city is empty', () {
        expect(
          _completeConfig().copyWith(city: '').isComplete,
          isFalse,
        );
      });

      test('returns false when installationNumber is empty', () {
        expect(
          _completeConfig().copyWith(installationNumber: '').isComplete,
          isFalse,
        );
      });
    });

    group('fullAddress', () {
      test('formats street, postal code, city, and province', () {
        final config = BusinessConfig(
          nif: nif,
          nombreRazon: 'Test',
          street: 'Calle Mayor 1',
          postalCode: '46001',
          city: 'Valencia',
          province: Province.fromCode('46')!,
          invoiceSeriesPrefix: InvoiceSeries.fromTrusted('A'),
          installationNumber: '001',
          softwareId: 'SW',
          softwareVersion: '1.0.0',
        );

        expect(
          config.fullAddress,
          'Calle Mayor 1, 46001 Valencia (Valencia)',
        );
      });
    });

    test('equality holds for same values', () {
      final a = BusinessConfig(
        nif: nif,
        nombreRazon: 'Same',
        street: 'Calle Mayor 1',
        postalCode: '46001',
        city: 'Valencia',
        province: Province.fromCode('46')!,
        invoiceSeriesPrefix: InvoiceSeries.fromTrusted('A'),
        installationNumber: '001',
        softwareId: 'MOLLAR-TPV',
        softwareVersion: '1.0.0',
      );
      final b = a.copyWith();
      expect(a, equals(b));
    });
  });
}
