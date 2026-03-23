import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_data/converters/spanish_tax_id_converter.dart';
import 'package:mollar_tpv/core/core_domain/value_objects/spanish_tax_id.dart';

void main() {
  const converter = SpanishTaxIdConverter();

  group('SpanishTaxIdConverter', () {
    test('toSql returns the normalized string value', () {
      final nif = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      expect(converter.toSql(nif), '12345678Z');
    });

    test('fromSql returns Nif for a valid NIF string', () {
      final result = converter.fromSql('12345678Z');
      expect(result, isA<Nif>());
      expect(result.value, '12345678Z');
    });

    test('fromSql returns Nie for a valid NIE string', () {
      final result = converter.fromSql('X0000000T');
      expect(result, isA<Nie>());
    });

    test('fromSql returns Cif for a valid CIF string', () {
      final result = converter.fromSql('B00000018');
      expect(result, isA<Cif>());
    });

    test('fromSql throws StateError for invalid string', () {
      expect(() => converter.fromSql('INVALID'), throwsA(isA<StateError>()));
    });

    test('round-trip: toSql then fromSql returns equivalent value', () {
      final original = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());
      final sql = converter.toSql(original);
      final restored = converter.fromSql(sql);
      expect(restored, equals(original));
    });
  });
}
