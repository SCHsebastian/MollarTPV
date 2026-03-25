import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('Province', () {
    test('values contains exactly 52 provinces', () {
      expect(Province.values.length, 52);
    });

    test('values is sorted alphabetically by name', () {
      // Use locale-aware comparison so accented chars (á, é, etc.) sort
      // alongside their base letter — matching Spanish dictionary order.
      String normalize(String s) => s
          .toLowerCase()
          .replaceAll(RegExp('[áàâä]'), 'a')
          .replaceAll(RegExp('[éèêë]'), 'e')
          .replaceAll(RegExp('[íìîï]'), 'i')
          .replaceAll(RegExp('[óòôö]'), 'o')
          .replaceAll(RegExp('[úùûü]'), 'u')
          .replaceAll('ñ', 'n');

      for (var i = 0; i < Province.values.length - 1; i++) {
        final current = normalize(Province.values[i].name);
        final next = normalize(Province.values[i + 1].name);
        expect(
          current.compareTo(next) <= 0,
          isTrue,
          reason: '${Province.values[i].name} should come before '
              '${Province.values[i + 1].name}',
        );
      }
    });

    test('fromCode returns correct province', () {
      final madrid = Province.fromCode('28');
      expect(madrid, isNotNull);
      expect(madrid!.name, 'Madrid');
      expect(madrid.code, '28');
    });

    test('fromCode returns null for invalid code', () {
      expect(Province.fromCode('00'), isNull);
      expect(Province.fromCode('53'), isNull);
      expect(Province.fromCode('99'), isNull);
    });

    test('fromName is case-insensitive', () {
      expect(Province.fromName('madrid')?.code, '28');
      expect(Province.fromName('MADRID')?.code, '28');
      expect(Province.fromName('Madrid')?.code, '28');
    });

    test('fromName returns null for unknown name', () {
      expect(Province.fromName('Atlantis'), isNull);
    });

    test('equality is based on code', () {
      final a = Province.fromCode('28');
      final b = Province.fromCode('28');
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('known provinces have correct codes', () {
      expect(Province.fromCode('08')?.name, 'Barcelona');
      expect(Province.fromCode('07')?.name, 'Illes Balears');
      expect(Province.fromCode('01')?.name, 'Álava');
      expect(Province.fromCode('51')?.name, 'Ceuta');
      expect(Province.fromCode('52')?.name, 'Melilla');
    });
  });
}
