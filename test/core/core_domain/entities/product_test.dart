import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';

void main() {
  group('Product', () {
    test('creates with required fields', () {
      const product = Product(
        id: 'prod-1',
        name: 'Corte caballero',
        ticketName: 'Corte cab.',
        pvp: 15.0,
        ivaType: IvaType.general,
      );

      expect(product.id, 'prod-1');
      expect(product.name, 'Corte caballero');
      expect(product.ticketName, 'Corte cab.');
      expect(product.pvp, 15.0);
      expect(product.ivaType, IvaType.general);
      expect(product.categoryId, isNull);
      expect(product.imagePath, isNull);
      expect(product.barcode, isNull);
    });

    test('creates with all optional fields', () {
      const product = Product(
        id: 'prod-2',
        name: 'Champú premium',
        ticketName: 'Champú prem.',
        pvp: 12.50,
        ivaType: IvaType.reducido,
        categoryId: 'cat-1',
        imagePath: 'catalog/products/prod-2.jpg',
        barcode: '8412345678901',
      );

      expect(product.categoryId, 'cat-1');
      expect(product.barcode, '8412345678901');
    });

    test('supports equality (freezed)', () {
      const a = Product(
        id: '1', name: 'A', ticketName: 'A', pvp: 10, ivaType: IvaType.general,
      );
      const b = Product(
        id: '1', name: 'A', ticketName: 'A', pvp: 10, ivaType: IvaType.general,
      );
      expect(a, equals(b));
    });
  });
}
