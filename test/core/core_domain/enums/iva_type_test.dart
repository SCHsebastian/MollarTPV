import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';

void main() {
  group('IvaType', () {
    test('general rate is 21%', () {
      expect(IvaType.general.rate, 21.0);
    });

    test('reducido rate is 10%', () {
      expect(IvaType.reducido.rate, 10.0);
    });

    test('superreducido rate is 4%', () {
      expect(IvaType.superreducido.rate, 4.0);
    });

    test('exento rate is 0%', () {
      expect(IvaType.exento.rate, 0.0);
    });
  });
}
