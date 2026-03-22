import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';

void main() {
  group('Category', () {
    test('creates with required fields', () {
      const category = Category(
        id: 'cat-1',
        name: 'Cortes',
        color: 0xFF1E88E5,
      );

      expect(category.id, 'cat-1');
      expect(category.name, 'Cortes');
      expect(category.color, 0xFF1E88E5);
      expect(category.imagePath, isNull);
    });

    test('creates with optional imagePath', () {
      const category = Category(
        id: 'cat-2',
        name: 'Tintes',
        color: 0xFFE53935,
        imagePath: 'catalog/categories/cat-2.jpg',
      );

      expect(category.imagePath, 'catalog/categories/cat-2.jpg');
    });

    test('supports equality (freezed)', () {
      const a = Category(id: '1', name: 'A', color: 0xFF000000);
      const b = Category(id: '1', name: 'A', color: 0xFF000000);
      expect(a, equals(b));
    });

    test('copyWith works', () {
      const original = Category(id: '1', name: 'A', color: 0xFF000000);
      final updated = original.copyWith(name: 'B');
      expect(updated.name, 'B');
      expect(updated.id, '1');
    });
  });
}
