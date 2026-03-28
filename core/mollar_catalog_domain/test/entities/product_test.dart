import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  group('Product', () {
    test('creates with required fields', () {
      final product = Product(
        id: 'prod-1',
        name: ProductName.fromTrusted('Corte caballero'),
        ticketName: 'Corte cab.',
        pvp: Money.fromTrusted(15.0),
        ivaType: IvaType.general,
      );

      expect(product.id, 'prod-1');
      expect(product.name.value, 'Corte caballero');
      expect(product.ticketName, 'Corte cab.');
      expect(product.pvp.value, 15.0);
      expect(product.ivaType, IvaType.general);
      expect(product.categoryId, isNull);
      expect(product.imagePath, isNull);
      expect(product.barcode, isNull);
    });

    test('creates with all optional fields', () {
      final product = Product(
        id: 'prod-2',
        name: ProductName.fromTrusted('Champú premium'),
        ticketName: 'Champú prem.',
        pvp: Money.fromTrusted(12.50),
        ivaType: IvaType.reducido,
        categoryId: 'cat-1',
        imagePath: 'catalog/products/prod-2.jpg',
        barcode: '8412345678901',
      );

      expect(product.categoryId, 'cat-1');
      expect(product.barcode, '8412345678901');
    });

    group('effectiveTicketName', () {
      test('returns ticketName when non-empty', () {
        final product = Product(
          id: '1',
          name: ProductName.fromTrusted('Corte caballero'),
          ticketName: 'Corte cab.',
          pvp: Money.fromTrusted(15),
          ivaType: IvaType.general,
        );
        expect(product.effectiveTicketName, 'Corte cab.');
      });

      test('returns name.value when ticketName is empty', () {
        final product = Product(
          id: '1',
          name: ProductName.fromTrusted('Corte caballero'),
          ticketName: '',
          pvp: Money.fromTrusted(15),
          ivaType: IvaType.general,
        );
        expect(product.effectiveTicketName, 'Corte caballero');
      });

      test('returns name.value when ticketName is whitespace', () {
        final product = Product(
          id: '1',
          name: ProductName.fromTrusted('Corte caballero'),
          ticketName: '   ',
          pvp: Money.fromTrusted(15),
          ivaType: IvaType.general,
        );
        expect(product.effectiveTicketName, 'Corte caballero');
      });
    });

    group('hasCategory', () {
      test('returns true when categoryId is set', () {
        final product = Product(
          id: '1',
          name: ProductName.fromTrusted('A'),
          ticketName: 'A',
          pvp: Money.fromTrusted(10),
          ivaType: IvaType.general,
          categoryId: 'cat-1',
        );
        expect(product.hasCategory, isTrue);
      });

      test('returns false when categoryId is null', () {
        final product = Product(
          id: '1',
          name: ProductName.fromTrusted('A'),
          ticketName: 'A',
          pvp: Money.fromTrusted(10),
          ivaType: IvaType.general,
        );
        expect(product.hasCategory, isFalse);
      });
    });

    group('hasBarcode', () {
      test('returns true when barcode is non-empty', () {
        final product = Product(
          id: '1',
          name: ProductName.fromTrusted('A'),
          ticketName: 'A',
          pvp: Money.fromTrusted(10),
          ivaType: IvaType.general,
          barcode: '12345',
        );
        expect(product.hasBarcode, isTrue);
      });

      test('returns false when barcode is null', () {
        final product = Product(
          id: '1',
          name: ProductName.fromTrusted('A'),
          ticketName: 'A',
          pvp: Money.fromTrusted(10),
          ivaType: IvaType.general,
        );
        expect(product.hasBarcode, isFalse);
      });

      test('returns false when barcode is empty string', () {
        final product = Product(
          id: '1',
          name: ProductName.fromTrusted('A'),
          ticketName: 'A',
          pvp: Money.fromTrusted(10),
          ivaType: IvaType.general,
          barcode: '',
        );
        expect(product.hasBarcode, isFalse);
      });
    });

    test('supports equality (freezed)', () {
      final a = Product(
        id: '1',
        name: ProductName.fromTrusted('A'),
        ticketName: 'A',
        pvp: Money.fromTrusted(10),
        ivaType: IvaType.general,
      );
      final b = Product(
        id: '1',
        name: ProductName.fromTrusted('A'),
        ticketName: 'A',
        pvp: Money.fromTrusted(10),
        ivaType: IvaType.general,
      );
      expect(a, equals(b));
    });
  });
}
