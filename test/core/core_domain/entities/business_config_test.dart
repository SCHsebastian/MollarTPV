import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_domain/entities/business_config.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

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
        province: 'Valencia',
        invoiceSeriesPrefix: 'A',
        installationNumber: '001',
        softwareId: 'MOLLAR-TPV',
        softwareVersion: '1.0.0',
      );

      expect(config.nif, nif);
      expect(config.nombreRazon, 'Peluquería Mollar S.L.');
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
        province: 'Valencia',
        invoiceSeriesPrefix: 'A',
        installationNumber: '001',
        softwareId: 'MOLLAR-TPV',
        softwareVersion: '1.0.0',
      );

      final updated = config.copyWith(nombreRazon: 'Updated');
      expect(updated.nombreRazon, 'Updated');
      expect(updated.nif, nif); // unchanged
    });

    test('equality holds for same values', () {
      final a = BusinessConfig(
        nif: nif,
        nombreRazon: 'Same',
        street: 'Calle Mayor 1',
        postalCode: '46001',
        city: 'Valencia',
        province: 'Valencia',
        invoiceSeriesPrefix: 'A',
        installationNumber: '001',
        softwareId: 'MOLLAR-TPV',
        softwareVersion: '1.0.0',
      );
      final b = a.copyWith();
      expect(a, equals(b));
    });
  });
}
