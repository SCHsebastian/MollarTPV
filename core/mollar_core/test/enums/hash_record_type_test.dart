import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('HashRecordType', () {
    test('fromString parses "alta"', () {
      expect(HashRecordType.fromString('alta'), HashRecordType.alta);
    });

    test('fromString parses "anulacion"', () {
      expect(HashRecordType.fromString('anulacion'), HashRecordType.anulacion);
    });

    test('fromString throws on unknown value', () {
      expect(
        () => HashRecordType.fromString('ALTA'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('fromString throws on empty string', () {
      expect(
        () => HashRecordType.fromString(''),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('toDbString round-trips correctly', () {
      for (final type in HashRecordType.values) {
        expect(HashRecordType.fromString(type.toDbString()), type);
      }
    });
  });
}
