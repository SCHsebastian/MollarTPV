import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';

void main() {
  group('Category', () {
    test('creates with required fields', () {
      final category = Category(
        id: 'cat-1',
        name: CategoryName.fromTrusted('Cortes'),
        color: 0xFF1E88E5,
      );

      expect(category.id, 'cat-1');
      expect(category.name.value, 'Cortes');
      expect(category.color, 0xFF1E88E5);
      expect(category.imagePath, isNull);
    });

    test('creates with optional imagePath', () {
      final category = Category(
        id: 'cat-2',
        name: CategoryName.fromTrusted('Tintes'),
        color: 0xFFE53935,
        imagePath: 'catalog/categories/cat-2.jpg',
      );

      expect(category.imagePath, 'catalog/categories/cat-2.jpg');
    });

    test('supports equality (freezed)', () {
      final a = Category(
        id: '1',
        name: CategoryName.fromTrusted('A'),
        color: 0xFF000000,
      );
      final b = Category(
        id: '1',
        name: CategoryName.fromTrusted('A'),
        color: 0xFF000000,
      );
      expect(a, equals(b));
    });

    test('copyWith works', () {
      final original = Category(
        id: '1',
        name: CategoryName.fromTrusted('A'),
        color: 0xFF000000,
      );
      final updated = original.copyWith(name: CategoryName.fromTrusted('B'));
      expect(updated.name.value, 'B');
      expect(updated.id, '1');
    });
  });
}
