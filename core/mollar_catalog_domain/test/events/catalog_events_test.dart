import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';

void main() {
  group('CategoryCreated', () {
    test('populates fields and payload', () {
      final event = CategoryCreated(
        categoryId: 'cat-1',
        categoryName: 'Servicios',
      );
      expect(event.categoryId, 'cat-1');
      expect(event.categoryName, 'Servicios');
      expect(event.aggregateId, 'cat-1');
      expect(event.aggregateType, 'Category');
      expect(event.eventType, 'CategoryCreated');
      expect(event.toPayload(), {
        'categoryId': 'cat-1',
        'categoryName': 'Servicios',
      });
      expect(event.eventId, isNotEmpty);
      expect(event.occurredAt, isA<DateTime>());
    });
  });

  group('CategoryUpdated', () {
    test('populates fields and payload', () {
      final event = CategoryUpdated(
        categoryId: 'cat-1',
        categoryName: 'Productos',
      );
      expect(event.eventType, 'CategoryUpdated');
      expect(event.toPayload(), {
        'categoryId': 'cat-1',
        'categoryName': 'Productos',
      });
    });
  });

  group('CategoryDeleted', () {
    test('populates fields and payload', () {
      final event = CategoryDeleted(categoryId: 'cat-1');
      expect(event.eventType, 'CategoryDeleted');
      expect(event.toPayload(), {'categoryId': 'cat-1'});
    });
  });

  group('ProductCreated', () {
    test('populates fields and payload', () {
      final event = ProductCreated(
        productId: 'prod-1',
        productName: 'Corte caballero',
        pvp: 15.0,
      );
      expect(event.productId, 'prod-1');
      expect(event.productName, 'Corte caballero');
      expect(event.pvp, 15.0);
      expect(event.aggregateId, 'prod-1');
      expect(event.aggregateType, 'Product');
      expect(event.eventType, 'ProductCreated');
      expect(event.toPayload(), {
        'productId': 'prod-1',
        'productName': 'Corte caballero',
        'pvp': 15.0,
      });
    });
  });

  group('ProductUpdated', () {
    test('populates fields and payload', () {
      final event = ProductUpdated(
        productId: 'prod-1',
        productName: 'Corte señora',
      );
      expect(event.eventType, 'ProductUpdated');
      expect(event.toPayload(), {
        'productId': 'prod-1',
        'productName': 'Corte señora',
      });
    });
  });

  group('ProductDeleted', () {
    test('populates fields and payload', () {
      final event = ProductDeleted(productId: 'prod-1');
      expect(event.eventType, 'ProductDeleted');
      expect(event.toPayload(), {'productId': 'prod-1'});
    });
  });
}
