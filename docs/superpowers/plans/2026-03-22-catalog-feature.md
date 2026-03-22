# Catalog Feature Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add product and category management (catalog) to PalmaPOS, update invoice schema to remove customerName and link line items to products.

**Architecture:** Clean Architecture + DDD. Shared entities/interfaces in `core/`, feature-specific CRUD in `feature_catalog/`. Separate CategoryBloc and ProductBloc coordinated at page level. TDD with `mocktail` and `bloc_test`.

**Tech Stack:** Flutter, Drift, flutter_bloc, fpdart, freezed, GetIt, go_router, mocktail, bloc_test

**Spec:** `docs/superpowers/specs/2026-03-22-catalog-feature-design.md`

---

### Task 1: Core — IvaType Enum

**Files:**
- Create: `lib/core/core_domain/enums/iva_type.dart`
- Test: `test/core/core_domain/enums/iva_type_test.dart`

- [ ] **Step 1: Write failing test for IvaType rates**

```dart
// test/core/core_domain/enums/iva_type_test.dart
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
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/core_domain/enums/iva_type_test.dart`
Expected: FAIL — file not found

- [ ] **Step 3: Implement IvaType enum**

```dart
// lib/core/core_domain/enums/iva_type.dart

/// Spanish IVA (VAT) tax types as defined by law.
///
/// These rates are fixed by Spanish tax legislation.
/// Stored in the database as the enum `.name` string.
enum IvaType {
  general(21.0),
  reducido(10.0),
  superreducido(4.0),
  exento(0.0);

  const IvaType(this.rate);

  /// The tax rate as a percentage (e.g., 21.0 for 21%).
  final double rate;
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/core/core_domain/enums/iva_type_test.dart`
Expected: ALL PASS

- [ ] **Step 5: Commit**

```bash
git add lib/core/core_domain/enums/iva_type.dart test/core/core_domain/enums/iva_type_test.dart
git commit -m "feat(core): add IvaType enum with Spanish tax rates"
```

---

### Task 2: Core — Category Entity

**Files:**
- Create: `lib/core/core_domain/entities/category.dart`
- Test: `test/core/core_domain/entities/category_test.dart`

- [ ] **Step 1: Write failing test**

```dart
// test/core/core_domain/entities/category_test.dart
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
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/core_domain/entities/category_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement Category entity**

```dart
// lib/core/core_domain/entities/category.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';

/// Domain entity representing a product category in the catalog.
///
/// Categories provide color-coded grouping for the POS sales grid.
/// The [color] field stores an ARGB hex value (Flutter's Color.value).
@freezed
abstract class Category with _$Category {
  const factory Category({
    required String id,
    required String name,
    required int color,
    String? imagePath,
  }) = _Category;
}
```

- [ ] **Step 4: Run code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 5: Run test to verify it passes**

Run: `flutter test test/core/core_domain/entities/category_test.dart`
Expected: ALL PASS

- [ ] **Step 6: Commit**

```bash
git add lib/core/core_domain/entities/category.dart lib/core/core_domain/entities/category.freezed.dart test/core/core_domain/entities/category_test.dart
git commit -m "feat(core): add Category domain entity"
```

---

### Task 3: Core — Product Entity

**Files:**
- Create: `lib/core/core_domain/entities/product.dart`
- Test: `test/core/core_domain/entities/product_test.dart`

- [ ] **Step 1: Write failing test**

```dart
// test/core/core_domain/entities/product_test.dart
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
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/core_domain/entities/product_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement Product entity**

```dart
// lib/core/core_domain/entities/product.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';

part 'product.freezed.dart';

/// Domain entity representing a sellable product in the catalog.
///
/// [pvp] is the tax-inclusive price (Precio de Venta al Público).
/// [ticketName] is the abbreviated name printed on receipts.
@freezed
abstract class Product with _$Product {
  const factory Product({
    required String id,
    required String name,
    required String ticketName,
    required double pvp,
    required IvaType ivaType,
    String? categoryId,
    String? imagePath,
    String? barcode,
  }) = _Product;
}
```

- [ ] **Step 4: Run code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 5: Run test to verify it passes**

Run: `flutter test test/core/core_domain/entities/product_test.dart`
Expected: ALL PASS

- [ ] **Step 6: Commit**

```bash
git add lib/core/core_domain/entities/product.dart lib/core/core_domain/entities/product.freezed.dart test/core/core_domain/entities/product_test.dart
git commit -m "feat(core): add Product domain entity"
```

---

### Task 4: Core — Repository Interfaces

**Files:**
- Create: `lib/core/core_domain/repositories/category_repository.dart`
- Create: `lib/core/core_domain/repositories/product_repository.dart`

No tests needed — these are abstract interfaces. Correctness is verified when implementations are tested.

- [ ] **Step 1: Create CategoryRepository interface**

```dart
// lib/core/core_domain/repositories/category_repository.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';

/// Domain contract for category persistence.
///
/// Shared in core so multiple features (catalog, POS) can depend on it.
/// The data layer in feature_catalog provides the implementation.
abstract class CategoryRepository {
  Future<Either<Failure, List<Category>>> getCategories();
  Future<Either<Failure, Category>> getCategoryById(String id);
  Future<Either<Failure, Category>> createCategory(Category category);
  Future<Either<Failure, Category>> updateCategory(Category category);

  /// Deletes a category. If [deleteProducts] is true, cascade-deletes
  /// all products in the category. Otherwise, orphans them (sets categoryId = null).
  Future<Either<Failure, Unit>> deleteCategory(
    String id, {
    required bool deleteProducts,
  });
}
```

- [ ] **Step 2: Create ProductRepository interface**

```dart
// lib/core/core_domain/repositories/product_repository.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';

/// Domain contract for product persistence.
///
/// Shared in core so multiple features (catalog, POS, invoicing) can depend on it.
abstract class ProductRepository {
  /// Returns all products, optionally filtered by [categoryId].
  Future<Either<Failure, List<Product>>> getProducts({String? categoryId});
  Future<Either<Failure, Product>> getProductById(String id);
  Future<Either<Failure, Product?>> getProductByBarcode(String barcode);
  Future<Either<Failure, Product>> createProduct(Product product);
  Future<Either<Failure, Product>> updateProduct(Product product);
  Future<Either<Failure, Unit>> deleteProduct(String id);
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/core/core_domain/repositories/category_repository.dart lib/core/core_domain/repositories/product_repository.dart
git commit -m "feat(core): add CategoryRepository and ProductRepository interfaces"
```

---

### Task 5: Core — ImageService

**Files:**
- Create: `lib/core/core_data/services/image_service.dart`
- Test: `test/core/core_data/services/image_service_test.dart`

- [ ] **Step 1: Write failing test**

```dart
// test/core/core_data/services/image_service_test.dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_data/services/image_service.dart';

void main() {
  late ImageService imageService;
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('image_service_test_');
    imageService = ImageService(baseDir: tempDir.path);
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('ImageService', () {
    test('resolveFullPath returns absolute path from relative', () {
      final result = imageService.resolveFullPath('catalog/products/p1.jpg');
      expect(result, '${tempDir.path}/catalog/products/p1.jpg');
    });

    test('saveImage writes file and returns relative path', () async {
      final sourceFile = File('${tempDir.path}/source.jpg');
      sourceFile.writeAsBytesSync([0xFF, 0xD8, 0xFF]); // fake JPEG header

      final relativePath = await imageService.saveProductImage(
        productId: 'prod-1',
        sourceFile: sourceFile,
      );

      expect(relativePath, 'catalog/products/prod-1.jpg');
      expect(File(imageService.resolveFullPath(relativePath)).existsSync(), isTrue);
    });

    test('deleteImage removes file if it exists', () async {
      final relativePath = 'catalog/products/prod-1.jpg';
      final fullPath = imageService.resolveFullPath(relativePath);
      final file = File(fullPath);
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync([0xFF]);

      await imageService.deleteImage(relativePath);

      expect(file.existsSync(), isFalse);
    });

    test('deleteImage does nothing if file does not exist', () async {
      // Should not throw
      await imageService.deleteImage('catalog/products/nonexistent.jpg');
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/core_data/services/image_service_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement ImageService**

```dart
// lib/core/core_data/services/image_service.dart
import 'dart:io';

import 'package:path/path.dart' as p;

/// Resolves relative image paths to absolute local paths.
///
/// Uses a convention-based directory structure:
/// - `catalog/categories/{id}.{ext}`
/// - `catalog/products/{id}.{ext}`
///
/// The [baseDir] is the app's documents directory at runtime,
/// or a temp directory for testing.
class ImageService {
  ImageService({required String baseDir}) : _baseDir = baseDir;

  final String _baseDir;

  /// Converts a relative path to an absolute local path.
  String resolveFullPath(String relativePath) {
    return p.join(_baseDir, relativePath);
  }

  /// Saves a product image. Returns the relative path.
  Future<String> saveProductImage({
    required String productId,
    required File sourceFile,
  }) async {
    final ext = p.extension(sourceFile.path).isEmpty
        ? '.jpg'
        : p.extension(sourceFile.path);
    final relativePath = 'catalog/products/$productId$ext';
    return _saveFile(sourceFile, relativePath);
  }

  /// Saves a category image. Returns the relative path.
  Future<String> saveCategoryImage({
    required String categoryId,
    required File sourceFile,
  }) async {
    final ext = p.extension(sourceFile.path).isEmpty
        ? '.jpg'
        : p.extension(sourceFile.path);
    final relativePath = 'catalog/categories/$categoryId$ext';
    return _saveFile(sourceFile, relativePath);
  }

  /// Deletes an image file at the given relative path if it exists.
  Future<void> deleteImage(String relativePath) async {
    final file = File(resolveFullPath(relativePath));
    if (file.existsSync()) {
      await file.delete();
    }
  }

  Future<String> _saveFile(File source, String relativePath) async {
    final destination = File(resolveFullPath(relativePath));
    await destination.parent.create(recursive: true);
    await source.copy(destination.path);
    return relativePath;
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/core/core_data/services/image_service_test.dart`
Expected: ALL PASS

- [ ] **Step 5: Commit**

```bash
git add lib/core/core_data/services/image_service.dart test/core/core_data/services/image_service_test.dart
git commit -m "feat(core): add ImageService for relative image path resolution"
```

---

### Task 6: Catalog — Drift Tables + Code Generation

**Files:**
- Create: `lib/features/feature_catalog/data/tables/catalog_tables.dart`
- Modify: `lib/core/core_data/database/app_database.dart`

- [ ] **Step 1: Create Drift table definitions**

```dart
// lib/features/feature_catalog/data/tables/catalog_tables.dart
import 'package:drift/drift.dart';

/// Drift table for persisting product categories.
@DataClassName('CategoryRecord')
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get color => integer()();
  TextColumn get imagePath => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Drift table for persisting products.
@DataClassName('ProductRecord')
class Products extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get ticketName => text()();
  RealColumn get pvp => real()();
  TextColumn get ivaType => text()();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get imagePath => text().nullable()();
  TextColumn get barcode => text().nullable().unique()();

  @override
  Set<Column> get primaryKey => {id};
}
```

- [ ] **Step 2: Update AppDatabase to include catalog tables**

Modify `lib/core/core_data/database/app_database.dart`:

- Add import: `import 'package:mollar_tpv/features/feature_catalog/data/tables/catalog_tables.dart';`
- Update `@DriftDatabase` annotation to: `@DriftDatabase(tables: [Invoices, InvoiceLineItems, Categories, Products])`
- Change `schemaVersion` from `1` to `2`
- Add destructive fallback migration:

```dart
@override
MigrationStrategy get migration => MigrationStrategy(
      onUpgrade: (migrator, from, to) async {
        // Destructive migration during development — no production users.
        await migrator.deleteTable('invoice_line_items');
        await migrator.deleteTable('invoices');
        await migrator.createAll();
      },
    );
```

- [ ] **Step 3: Run code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 4: Verify the app compiles**

Run: `flutter analyze`
Expected: No errors

- [ ] **Step 5: Commit**

```bash
git add lib/features/feature_catalog/data/tables/catalog_tables.dart lib/core/core_data/database/app_database.dart lib/core/core_data/database/app_database.g.dart
git commit -m "feat(catalog): add Drift tables for Categories and Products"
```

---

### Task 7: Catalog — Category DAO

**Files:**
- Create: `lib/features/feature_catalog/data/datasources/category_dao.dart`

- [ ] **Step 1: Implement CategoryDao**

```dart
// lib/features/feature_catalog/data/datasources/category_dao.dart
import 'package:drift/drift.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/features/feature_catalog/data/tables/catalog_tables.dart';

part 'category_dao.g.dart';

/// DAO for category persistence operations.
@DriftAccessor(tables: [Categories, Products])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(super.attachedDatabase);

  Future<List<CategoryRecord>> getAllCategories() {
    return select(categories).get();
  }

  Future<CategoryRecord?> getCategoryById(String id) {
    return (select(categories)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertCategory(CategoriesCompanion category) {
    return into(categories).insert(category);
  }

  Future<void> updateCategory(CategoriesCompanion category) {
    return (update(categories)..where((t) => t.id.equals(category.id.value)))
        .write(category);
  }

  /// Deletes a category. If [deleteProducts] is true, also deletes all
  /// products with that categoryId. Otherwise, sets their categoryId to null.
  Future<void> deleteCategoryById(
    String id, {
    required bool deleteProducts,
  }) {
    return transaction(() async {
      if (deleteProducts) {
        await (delete(products)..where((t) => t.categoryId.equals(id))).go();
      } else {
        await (update(products)..where((t) => t.categoryId.equals(id)))
            .write(const ProductsCompanion(categoryId: Value(null)));
      }
      await (delete(categories)..where((t) => t.id.equals(id))).go();
    });
  }
}
```

- [ ] **Step 2: Run code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 3: Verify compilation**

Run: `flutter analyze`

- [ ] **Step 4: Commit**

```bash
git add lib/features/feature_catalog/data/datasources/category_dao.dart lib/features/feature_catalog/data/datasources/category_dao.g.dart
git commit -m "feat(catalog): add CategoryDao with CRUD operations"
```

---

### Task 8: Catalog — Product DAO

**Files:**
- Create: `lib/features/feature_catalog/data/datasources/product_dao.dart`

- [ ] **Step 1: Implement ProductDao**

```dart
// lib/features/feature_catalog/data/datasources/product_dao.dart
import 'package:drift/drift.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/features/feature_catalog/data/tables/catalog_tables.dart';

part 'product_dao.g.dart';

/// DAO for product persistence operations.
@DriftAccessor(tables: [Products])
class ProductDao extends DatabaseAccessor<AppDatabase>
    with _$ProductDaoMixin {
  ProductDao(super.attachedDatabase);

  /// Returns all products, optionally filtered by [categoryId].
  Future<List<ProductRecord>> getProducts({String? categoryId}) {
    final query = select(products);
    if (categoryId != null) {
      query.where((t) => t.categoryId.equals(categoryId));
    }
    return query.get();
  }

  Future<ProductRecord?> getProductById(String id) {
    return (select(products)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<ProductRecord?> getProductByBarcode(String barcode) {
    return (select(products)..where((t) => t.barcode.equals(barcode)))
        .getSingleOrNull();
  }

  Future<void> insertProduct(ProductsCompanion product) {
    return into(products).insert(product);
  }

  Future<void> updateProduct(ProductsCompanion product) {
    return (update(products)..where((t) => t.id.equals(product.id.value)))
        .write(product);
  }

  Future<void> deleteProductById(String id) {
    return (delete(products)..where((t) => t.id.equals(id))).go();
  }
}
```

- [ ] **Step 2: Run code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 3: Verify compilation**

Run: `flutter analyze`

- [ ] **Step 4: Commit**

```bash
git add lib/features/feature_catalog/data/datasources/product_dao.dart lib/features/feature_catalog/data/datasources/product_dao.g.dart
git commit -m "feat(catalog): add ProductDao with CRUD and barcode lookup"
```

---

### Task 9: Catalog — Category Repository Implementation

**Files:**
- Create: `lib/features/feature_catalog/data/repositories/category_repository_impl.dart`
- Test: `test/features/feature_catalog/data/repositories/category_repository_impl_test.dart`

- [ ] **Step 1: Write failing test**

```dart
// test/features/feature_catalog/data/repositories/category_repository_impl_test.dart
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/features/feature_catalog/data/datasources/category_dao.dart';
import 'package:mollar_tpv/features/feature_catalog/data/repositories/category_repository_impl.dart';

void main() {
  late AppDatabase db;
  late CategoryDao categoryDao;
  late CategoryRepositoryImpl repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    categoryDao = CategoryDao(db);
    repository = CategoryRepositoryImpl(categoryDao: categoryDao);
  });

  tearDown(() async {
    await db.close();
  });

  group('CategoryRepositoryImpl', () {
    test('createCategory inserts and returns category', () async {
      final result = await repository.createCategory(
        const Category(id: 'cat-1', name: 'Cortes', color: 0xFF1E88E5),
      );

      result.fold(
        (failure) => fail('Expected Right, got Left: ${failure.message}'),
        (category) {
          expect(category.id, 'cat-1');
          expect(category.name, 'Cortes');
        },
      );
    });

    test('getCategories returns all categories', () async {
      await repository.createCategory(
        const Category(id: 'cat-1', name: 'Cortes', color: 0xFF1E88E5),
      );
      await repository.createCategory(
        const Category(id: 'cat-2', name: 'Tintes', color: 0xFFE53935),
      );

      final result = await repository.getCategories();

      result.fold(
        (failure) => fail('Expected Right, got Left'),
        (categories) => expect(categories.length, 2),
      );
    });

    test('deleteCategory with orphan sets categoryId to null', () async {
      await repository.createCategory(
        const Category(id: 'cat-1', name: 'Cortes', color: 0xFF1E88E5),
      );

      final result = await repository.deleteCategory('cat-1', deleteProducts: false);

      result.fold(
        (failure) => fail('Expected Right, got Left'),
        (_) {}, // success
      );

      final getResult = await repository.getCategories();
      getResult.fold(
        (failure) => fail('Expected Right'),
        (categories) => expect(categories, isEmpty),
      );
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/feature_catalog/data/repositories/category_repository_impl_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement CategoryRepositoryImpl**

```dart
// lib/features/feature_catalog/data/repositories/category_repository_impl.dart
import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/features/feature_catalog/data/datasources/category_dao.dart';
import 'package:mollar_tpv/features/feature_catalog/data/tables/catalog_tables.dart';

/// Concrete implementation of [CategoryRepository].
class CategoryRepositoryImpl implements CategoryRepository {
  CategoryRepositoryImpl({required CategoryDao categoryDao})
      : _categoryDao = categoryDao;

  final CategoryDao _categoryDao;

  @override
  Future<Either<Failure, List<Category>>> getCategories() async {
    try {
      final records = await _categoryDao.getAllCategories();
      return Right(records.map(_toDomain).toList());
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get categories: $e'));
    }
  }

  @override
  Future<Either<Failure, Category>> getCategoryById(String id) async {
    try {
      final record = await _categoryDao.getCategoryById(id);
      if (record == null) {
        return const Left(CacheFailure('Category not found'));
      }
      return Right(_toDomain(record));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get category: $e'));
    }
  }

  @override
  Future<Either<Failure, Category>> createCategory(Category category) async {
    try {
      await _categoryDao.insertCategory(
        CategoriesCompanion.insert(
          id: category.id,
          name: category.name,
          color: category.color,
          imagePath: Value(category.imagePath),
        ),
      );
      return Right(category);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to create category: $e'));
    }
  }

  @override
  Future<Either<Failure, Category>> updateCategory(Category category) async {
    try {
      await _categoryDao.updateCategory(
        CategoriesCompanion(
          id: Value(category.id),
          name: Value(category.name),
          color: Value(category.color),
          imagePath: Value(category.imagePath),
        ),
      );
      return Right(category);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to update category: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteCategory(
    String id, {
    required bool deleteProducts,
  }) async {
    try {
      await _categoryDao.deleteCategoryById(id, deleteProducts: deleteProducts);
      return const Right(unit);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to delete category: $e'));
    }
  }

  Category _toDomain(CategoryRecord record) {
    return Category(
      id: record.id,
      name: record.name,
      color: record.color,
      imagePath: record.imagePath,
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/feature_catalog/data/repositories/category_repository_impl_test.dart`
Expected: ALL PASS

- [ ] **Step 5: Commit**

```bash
git add lib/features/feature_catalog/data/repositories/category_repository_impl.dart test/features/feature_catalog/data/repositories/category_repository_impl_test.dart
git commit -m "feat(catalog): add CategoryRepositoryImpl with Drift persistence"
```

---

### Task 10: Catalog — Product Repository Implementation

**Files:**
- Create: `lib/features/feature_catalog/data/repositories/product_repository_impl.dart`
- Test: `test/features/feature_catalog/data/repositories/product_repository_impl_test.dart`

- [ ] **Step 1: Write failing test**

```dart
// test/features/feature_catalog/data/repositories/product_repository_impl_test.dart
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_tpv/core/core_data/database/app_database.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/features/feature_catalog/data/datasources/product_dao.dart';
import 'package:mollar_tpv/features/feature_catalog/data/repositories/product_repository_impl.dart';

void main() {
  late AppDatabase db;
  late ProductDao productDao;
  late ProductRepositoryImpl repository;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    productDao = ProductDao(db);
    repository = ProductRepositoryImpl(productDao: productDao);
  });

  tearDown(() async {
    await db.close();
  });

  group('ProductRepositoryImpl', () {
    const product = Product(
      id: 'prod-1',
      name: 'Corte caballero',
      ticketName: 'Corte cab.',
      pvp: 15.0,
      ivaType: IvaType.general,
    );

    test('createProduct inserts and returns product', () async {
      final result = await repository.createProduct(product);

      result.fold(
        (failure) => fail('Expected Right, got Left: ${failure.message}'),
        (p) {
          expect(p.id, 'prod-1');
          expect(p.name, 'Corte caballero');
          expect(p.ivaType, IvaType.general);
        },
      );
    });

    test('getProducts returns all products', () async {
      await repository.createProduct(product);
      await repository.createProduct(
        product.copyWith(id: 'prod-2', name: 'Tinte', ticketName: 'Tinte'),
      );

      final result = await repository.getProducts();

      result.fold(
        (failure) => fail('Expected Right'),
        (products) => expect(products.length, 2),
      );
    });

    test('getProductByBarcode returns matching product', () async {
      await repository.createProduct(
        product.copyWith(barcode: '8412345678901'),
      );

      final result = await repository.getProductByBarcode('8412345678901');

      result.fold(
        (failure) => fail('Expected Right'),
        (p) => expect(p?.barcode, '8412345678901'),
      );
    });

    test('getProductByBarcode returns null for no match', () async {
      final result = await repository.getProductByBarcode('0000000000000');

      result.fold(
        (failure) => fail('Expected Right'),
        (p) => expect(p, isNull),
      );
    });

    test('deleteProduct removes product', () async {
      await repository.createProduct(product);
      await repository.deleteProduct('prod-1');

      final result = await repository.getProducts();
      result.fold(
        (failure) => fail('Expected Right'),
        (products) => expect(products, isEmpty),
      );
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/feature_catalog/data/repositories/product_repository_impl_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement ProductRepositoryImpl**

```dart
// lib/features/feature_catalog/data/repositories/product_repository_impl.dart
import 'package:drift/drift.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/features/feature_catalog/data/datasources/product_dao.dart';
import 'package:mollar_tpv/features/feature_catalog/data/tables/catalog_tables.dart';

/// Concrete implementation of [ProductRepository].
class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({required ProductDao productDao})
      : _productDao = productDao;

  final ProductDao _productDao;

  @override
  Future<Either<Failure, List<Product>>> getProducts({
    String? categoryId,
  }) async {
    try {
      final records = await _productDao.getProducts(categoryId: categoryId);
      return Right(records.map(_toDomain).toList());
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get products: $e'));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(String id) async {
    try {
      final record = await _productDao.getProductById(id);
      if (record == null) {
        return const Left(CacheFailure('Product not found'));
      }
      return Right(_toDomain(record));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get product: $e'));
    }
  }

  @override
  Future<Either<Failure, Product?>> getProductByBarcode(
    String barcode,
  ) async {
    try {
      final record = await _productDao.getProductByBarcode(barcode);
      return Right(record == null ? null : _toDomain(record));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to get product by barcode: $e'));
    }
  }

  @override
  Future<Either<Failure, Product>> createProduct(Product product) async {
    try {
      await _productDao.insertProduct(
        ProductsCompanion.insert(
          id: product.id,
          name: product.name,
          ticketName: product.ticketName,
          pvp: product.pvp,
          ivaType: product.ivaType.name,
          categoryId: Value(product.categoryId),
          imagePath: Value(product.imagePath),
          barcode: Value(product.barcode),
        ),
      );
      return Right(product);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to create product: $e'));
    }
  }

  @override
  Future<Either<Failure, Product>> updateProduct(Product product) async {
    try {
      await _productDao.updateProduct(
        ProductsCompanion(
          id: Value(product.id),
          name: Value(product.name),
          ticketName: Value(product.ticketName),
          pvp: Value(product.pvp),
          ivaType: Value(product.ivaType.name),
          categoryId: Value(product.categoryId),
          imagePath: Value(product.imagePath),
          barcode: Value(product.barcode),
        ),
      );
      return Right(product);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to update product: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteProduct(String id) async {
    try {
      await _productDao.deleteProductById(id);
      return const Right(unit);
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to delete product: $e'));
    }
  }

  Product _toDomain(ProductRecord record) {
    return Product(
      id: record.id,
      name: record.name,
      ticketName: record.ticketName,
      pvp: record.pvp,
      ivaType: IvaType.values.byName(record.ivaType),
      categoryId: record.categoryId,
      imagePath: record.imagePath,
      barcode: record.barcode,
    );
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/feature_catalog/data/repositories/product_repository_impl_test.dart`
Expected: ALL PASS

- [ ] **Step 5: Commit**

```bash
git add lib/features/feature_catalog/data/repositories/product_repository_impl.dart test/features/feature_catalog/data/repositories/product_repository_impl_test.dart
git commit -m "feat(catalog): add ProductRepositoryImpl with Drift persistence"
```

---

### Task 11: Catalog — Category Use Cases

**Files:**
- Create: `lib/features/feature_catalog/domain/usecases/create_category_use_case.dart`
- Create: `lib/features/feature_catalog/domain/usecases/update_category_use_case.dart`
- Create: `lib/features/feature_catalog/domain/usecases/delete_category_use_case.dart`
- Create: `lib/features/feature_catalog/domain/usecases/get_categories_use_case.dart`
- Test: `test/features/feature_catalog/domain/usecases/category_use_cases_test.dart`

- [ ] **Step 1: Write failing test**

```dart
// test/features/feature_catalog/domain/usecases/category_use_cases_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_categories_use_case.dart';

class MockCategoryRepository extends Mock implements CategoryRepository {}

void main() {
  late MockCategoryRepository mockRepo;

  setUp(() {
    mockRepo = MockCategoryRepository();
    registerFallbackValue(
      const Category(id: '', name: '', color: 0),
    );
  });

  group('CreateCategoryUseCase', () {
    late CreateCategoryUseCase useCase;

    setUp(() => useCase = CreateCategoryUseCase(mockRepo));

    test('returns ValidationFailure when name is empty', () async {
      final result = await useCase(
        const CreateCategoryParams(name: '', color: 0xFF000000),
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('delegates to repository with generated UUID', () async {
      when(() => mockRepo.createCategory(any()))
          .thenAnswer((_) async => Right(
                const Category(id: 'id', name: 'Test', color: 0xFF000000),
              ));

      final result = await useCase(
        const CreateCategoryParams(name: 'Test', color: 0xFF000000),
      );

      expect(result.isRight(), isTrue);
      verify(() => mockRepo.createCategory(any())).called(1);
    });
  });

  group('GetCategoriesUseCase', () {
    late GetCategoriesUseCase useCase;

    setUp(() => useCase = GetCategoriesUseCase(mockRepo));

    test('returns list of categories from repository', () async {
      when(() => mockRepo.getCategories())
          .thenAnswer((_) async => const Right([]));

      final result = await useCase(const NoParams());

      expect(result.isRight(), isTrue);
      verify(() => mockRepo.getCategories()).called(1);
    });
  });

  group('DeleteCategoryUseCase', () {
    late DeleteCategoryUseCase useCase;

    setUp(() => useCase = DeleteCategoryUseCase(mockRepo));

    test('passes deleteProducts flag to repository', () async {
      when(() => mockRepo.deleteCategory(any(), deleteProducts: true))
          .thenAnswer((_) async => const Right(unit));

      await useCase(
        const DeleteCategoryParams(id: 'cat-1', deleteProducts: true),
      );

      verify(() => mockRepo.deleteCategory('cat-1', deleteProducts: true))
          .called(1);
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/feature_catalog/domain/usecases/category_use_cases_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement all four category use cases**

```dart
// lib/features/feature_catalog/domain/usecases/get_categories_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class GetCategoriesUseCase extends UseCase<List<Category>, NoParams> {
  GetCategoriesUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, List<Category>>> call(NoParams params) {
    return _repository.getCategories();
  }
}
```

```dart
// lib/features/feature_catalog/domain/usecases/create_category_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:uuid/uuid.dart';

class CreateCategoryUseCase extends UseCase<Category, CreateCategoryParams> {
  CreateCategoryUseCase(this._repository, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();
  final CategoryRepository _repository;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Category>> call(CreateCategoryParams params) {
    if (params.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('Category name cannot be empty')),
      );
    }

    final category = Category(
      id: _uuid.v4(),
      name: params.name.trim(),
      color: params.color,
      imagePath: params.imagePath,
    );

    return _repository.createCategory(category);
  }
}

class CreateCategoryParams {
  const CreateCategoryParams({
    required this.name,
    required this.color,
    this.imagePath,
  });

  final String name;
  final int color;
  final String? imagePath;
}
```

```dart
// lib/features/feature_catalog/domain/usecases/update_category_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class UpdateCategoryUseCase extends UseCase<Category, Category> {
  UpdateCategoryUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, Category>> call(Category params) {
    if (params.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('Category name cannot be empty')),
      );
    }
    return _repository.updateCategory(params);
  }
}
```

```dart
// lib/features/feature_catalog/domain/usecases/delete_category_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class DeleteCategoryUseCase extends UseCase<Unit, DeleteCategoryParams> {
  DeleteCategoryUseCase(this._repository);
  final CategoryRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(DeleteCategoryParams params) {
    return _repository.deleteCategory(
      params.id,
      deleteProducts: params.deleteProducts,
    );
  }
}

class DeleteCategoryParams {
  const DeleteCategoryParams({
    required this.id,
    required this.deleteProducts,
  });

  final String id;
  final bool deleteProducts;
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/feature_catalog/domain/usecases/category_use_cases_test.dart`
Expected: ALL PASS

- [ ] **Step 5: Commit**

```bash
git add lib/features/feature_catalog/domain/usecases/create_category_use_case.dart lib/features/feature_catalog/domain/usecases/update_category_use_case.dart lib/features/feature_catalog/domain/usecases/delete_category_use_case.dart lib/features/feature_catalog/domain/usecases/get_categories_use_case.dart test/features/feature_catalog/domain/usecases/category_use_cases_test.dart
git commit -m "feat(catalog): add category use cases with validation"
```

---

### Task 12: Catalog — Product Use Cases

**Files:**
- Create: `lib/features/feature_catalog/domain/usecases/create_product_use_case.dart`
- Create: `lib/features/feature_catalog/domain/usecases/update_product_use_case.dart`
- Create: `lib/features/feature_catalog/domain/usecases/delete_product_use_case.dart`
- Create: `lib/features/feature_catalog/domain/usecases/get_products_use_case.dart`
- Create: `lib/features/feature_catalog/domain/usecases/get_product_by_barcode_use_case.dart`
- Test: `test/features/feature_catalog/domain/usecases/product_use_cases_test.dart`

- [ ] **Step 1: Write failing test**

```dart
// test/features/feature_catalog/domain/usecases/product_use_cases_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_product_use_case.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository mockRepo;

  setUp(() {
    mockRepo = MockProductRepository();
    registerFallbackValue(
      const Product(
        id: '', name: '', ticketName: '', pvp: 0, ivaType: IvaType.general,
      ),
    );
  });

  group('CreateProductUseCase', () {
    late CreateProductUseCase useCase;

    setUp(() => useCase = CreateProductUseCase(mockRepo));

    test('returns ValidationFailure when name is empty', () async {
      final result = await useCase(
        const CreateProductParams(name: '', pvp: 10, ivaType: IvaType.general),
      );
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('returns ValidationFailure when pvp is zero', () async {
      final result = await useCase(
        const CreateProductParams(name: 'Test', pvp: 0, ivaType: IvaType.general),
      );
      expect(result.isLeft(), isTrue);
    });

    test('returns ValidationFailure when pvp is negative', () async {
      final result = await useCase(
        const CreateProductParams(name: 'Test', pvp: -5, ivaType: IvaType.general),
      );
      expect(result.isLeft(), isTrue);
    });

    test('defaults ticketName to name when not provided', () async {
      when(() => mockRepo.createProduct(any()))
          .thenAnswer((_) async => Right(
                const Product(
                  id: 'id',
                  name: 'Corte caballero',
                  ticketName: 'Corte caballero',
                  pvp: 15,
                  ivaType: IvaType.general,
                ),
              ));

      await useCase(
        const CreateProductParams(
          name: 'Corte caballero',
          pvp: 15,
          ivaType: IvaType.general,
        ),
      );

      final captured = verify(() => mockRepo.createProduct(captureAny()))
          .captured
          .single as Product;
      expect(captured.ticketName, 'Corte caballero');
    });

    test('uses provided ticketName when given', () async {
      when(() => mockRepo.createProduct(any()))
          .thenAnswer((_) async => Right(
                const Product(
                  id: 'id',
                  name: 'Corte caballero',
                  ticketName: 'Corte cab.',
                  pvp: 15,
                  ivaType: IvaType.general,
                ),
              ));

      await useCase(
        const CreateProductParams(
          name: 'Corte caballero',
          ticketName: 'Corte cab.',
          pvp: 15,
          ivaType: IvaType.general,
        ),
      );

      final captured = verify(() => mockRepo.createProduct(captureAny()))
          .captured
          .single as Product;
      expect(captured.ticketName, 'Corte cab.');
    });
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/feature_catalog/domain/usecases/product_use_cases_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement all five product use cases**

```dart
// lib/features/feature_catalog/domain/usecases/get_products_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class GetProductsUseCase extends UseCase<List<Product>, GetProductsParams> {
  GetProductsUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, List<Product>>> call(GetProductsParams params) {
    return _repository.getProducts(categoryId: params.categoryId);
  }
}

class GetProductsParams {
  const GetProductsParams({this.categoryId});
  final String? categoryId;
}
```

```dart
// lib/features/feature_catalog/domain/usecases/get_product_by_barcode_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class GetProductByBarcodeUseCase extends UseCase<Product?, String> {
  GetProductByBarcodeUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Product?>> call(String barcode) {
    return _repository.getProductByBarcode(barcode);
  }
}
```

```dart
// lib/features/feature_catalog/domain/usecases/create_product_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:uuid/uuid.dart';

class CreateProductUseCase extends UseCase<Product, CreateProductParams> {
  CreateProductUseCase(this._repository, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();
  final ProductRepository _repository;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Product>> call(CreateProductParams params) {
    if (params.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('Product name cannot be empty')),
      );
    }
    if (params.pvp <= 0) {
      return Future.value(
        const Left(ValidationFailure('Price must be greater than zero')),
      );
    }

    final ticketName = (params.ticketName?.trim().isNotEmpty ?? false)
        ? params.ticketName!.trim()
        : params.name.trim();

    final product = Product(
      id: _uuid.v4(),
      name: params.name.trim(),
      ticketName: ticketName,
      pvp: params.pvp,
      ivaType: params.ivaType,
      categoryId: params.categoryId,
      imagePath: params.imagePath,
      barcode: params.barcode,
    );

    return _repository.createProduct(product);
  }
}

class CreateProductParams {
  const CreateProductParams({
    required this.name,
    this.ticketName,
    required this.pvp,
    required this.ivaType,
    this.categoryId,
    this.imagePath,
    this.barcode,
  });

  final String name;
  final String? ticketName;
  final double pvp;
  final IvaType ivaType;
  final String? categoryId;
  final String? imagePath;
  final String? barcode;
}
```

```dart
// lib/features/feature_catalog/domain/usecases/update_product_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class UpdateProductUseCase extends UseCase<Product, Product> {
  UpdateProductUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Product>> call(Product product) {
    if (product.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('Product name cannot be empty')),
      );
    }
    if (product.pvp <= 0) {
      return Future.value(
        const Left(ValidationFailure('Price must be greater than zero')),
      );
    }

    final resolved = product.ticketName.trim().isEmpty
        ? product.copyWith(ticketName: product.name.trim())
        : product;

    return _repository.updateProduct(resolved);
  }
}
```

```dart
// lib/features/feature_catalog/domain/usecases/delete_product_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

class DeleteProductUseCase extends UseCase<Unit, String> {
  DeleteProductUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(String id) {
    return _repository.deleteProduct(id);
  }
}
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/features/feature_catalog/domain/usecases/product_use_cases_test.dart`
Expected: ALL PASS

- [ ] **Step 5: Commit**

```bash
git add lib/features/feature_catalog/domain/usecases/ test/features/feature_catalog/domain/usecases/product_use_cases_test.dart
git commit -m "feat(catalog): add product use cases with validation and ticketName defaulting"
```

---

### Task 13: Catalog — CategoryBloc

**Files:**
- Create: `lib/features/feature_catalog/presentation/bloc/category_event.dart`
- Create: `lib/features/feature_catalog/presentation/bloc/category_state.dart`
- Create: `lib/features/feature_catalog/presentation/bloc/category_bloc.dart`
- Test: `test/features/feature_catalog/presentation/bloc/category_bloc_test.dart`

- [ ] **Step 1: Write failing test**

```dart
// test/features/feature_catalog/presentation/bloc/category_bloc_test.dart
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_categories_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/update_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_event.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_state.dart';

class MockGetCategories extends Mock implements GetCategoriesUseCase {}
class MockCreateCategory extends Mock implements CreateCategoryUseCase {}
class MockUpdateCategory extends Mock implements UpdateCategoryUseCase {}
class MockDeleteCategory extends Mock implements DeleteCategoryUseCase {}

void main() {
  late MockGetCategories mockGet;
  late MockCreateCategory mockCreate;
  late MockUpdateCategory mockUpdate;
  late MockDeleteCategory mockDelete;

  const testCategory = Category(id: '1', name: 'Cortes', color: 0xFF000000);

  setUp(() {
    mockGet = MockGetCategories();
    mockCreate = MockCreateCategory();
    mockUpdate = MockUpdateCategory();
    mockDelete = MockDeleteCategory();

    registerFallbackValue(const NoParams());
    registerFallbackValue(const CreateCategoryParams(name: '', color: 0));
    registerFallbackValue(testCategory);
    registerFallbackValue(const DeleteCategoryParams(id: '', deleteProducts: false));
  });

  CategoryBloc buildBloc() => CategoryBloc(
        getCategoriesUseCase: mockGet,
        createCategoryUseCase: mockCreate,
        updateCategoryUseCase: mockUpdate,
        deleteCategoryUseCase: mockDelete,
      );

  group('CategoriesLoadRequested', () {
    blocTest<CategoryBloc, CategoryState>(
      'emits [loading, success] when getCategories succeeds',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => const Right([testCategory]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CategoriesLoadRequested()),
      expect: () => [
        const CategoryLoading(),
        const CategorySuccess(categories: [testCategory]),
      ],
    );

    blocTest<CategoryBloc, CategoryState>(
      'emits [loading, error] when getCategories fails',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => const Left(CacheFailure('db error')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CategoriesLoadRequested()),
      expect: () => [
        const CategoryLoading(),
        const CategoryError(message: 'db error'),
      ],
    );
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/feature_catalog/presentation/bloc/category_bloc_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement CategoryEvent**

```dart
// lib/features/feature_catalog/presentation/bloc/category_event.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'category_event.freezed.dart';

@freezed
sealed class CategoryEvent with _$CategoryEvent {
  const factory CategoryEvent.loadRequested() = CategoriesLoadRequested;

  const factory CategoryEvent.createRequested({
    required String name,
    required int color,
    String? imagePath,
  }) = CategoryCreateRequested;

  const factory CategoryEvent.updateRequested({
    required String id,
    required String name,
    required int color,
    String? imagePath,
  }) = CategoryUpdateRequested;

  const factory CategoryEvent.deleteRequested({
    required String categoryId,
    required bool deleteProducts,
  }) = CategoryDeleteRequested;
}
```

- [ ] **Step 4: Implement CategoryState**

```dart
// lib/features/feature_catalog/presentation/bloc/category_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';

part 'category_state.freezed.dart';

@freezed
sealed class CategoryState with _$CategoryState {
  const factory CategoryState.initial() = CategoryInitial;
  const factory CategoryState.loading() = CategoryLoading;
  const factory CategoryState.success({
    required List<Category> categories,
  }) = CategorySuccess;
  const factory CategoryState.error({required String message}) = CategoryError;
}
```

- [ ] **Step 5: Implement CategoryBloc**

```dart
// lib/features/feature_catalog/presentation/bloc/category_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_categories_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/update_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_event.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  CategoryBloc({
    required GetCategoriesUseCase getCategoriesUseCase,
    required CreateCategoryUseCase createCategoryUseCase,
    required UpdateCategoryUseCase updateCategoryUseCase,
    required DeleteCategoryUseCase deleteCategoryUseCase,
  })  : _getCategories = getCategoriesUseCase,
        _createCategory = createCategoryUseCase,
        _updateCategory = updateCategoryUseCase,
        _deleteCategory = deleteCategoryUseCase,
        super(const CategoryInitial()) {
    on<CategoriesLoadRequested>(_onLoad);
    on<CategoryCreateRequested>(_onCreate);
    on<CategoryUpdateRequested>(_onUpdate);
    on<CategoryDeleteRequested>(_onDelete);
  }

  final GetCategoriesUseCase _getCategories;
  final CreateCategoryUseCase _createCategory;
  final UpdateCategoryUseCase _updateCategory;
  final DeleteCategoryUseCase _deleteCategory;

  Future<void> _onLoad(
    CategoriesLoadRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    final result = await _getCategories(const NoParams());
    result.fold(
      (f) => emit(CategoryError(message: f.message)),
      (categories) => emit(CategorySuccess(categories: categories)),
    );
  }

  Future<void> _onCreate(
    CategoryCreateRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    final result = await _createCategory(
      CreateCategoryParams(
        name: event.name,
        color: event.color,
        imagePath: event.imagePath,
      ),
    );
    await result.fold(
      (f) async => emit(CategoryError(message: f.message)),
      (_) async {
        final refreshed = await _getCategories(const NoParams());
        refreshed.fold(
          (f) => emit(CategoryError(message: f.message)),
          (categories) => emit(CategorySuccess(categories: categories)),
        );
      },
    );
  }

  Future<void> _onUpdate(
    CategoryUpdateRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    final result = await _updateCategory(
      Category(
        id: event.id,
        name: event.name,
        color: event.color,
        imagePath: event.imagePath,
      ),
    );
    await result.fold(
      (f) async => emit(CategoryError(message: f.message)),
      (_) async {
        final refreshed = await _getCategories(const NoParams());
        refreshed.fold(
          (f) => emit(CategoryError(message: f.message)),
          (categories) => emit(CategorySuccess(categories: categories)),
        );
      },
    );
  }

  Future<void> _onDelete(
    CategoryDeleteRequested event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());
    final result = await _deleteCategory(
      DeleteCategoryParams(
        id: event.categoryId,
        deleteProducts: event.deleteProducts,
      ),
    );
    await result.fold(
      (f) async => emit(CategoryError(message: f.message)),
      (_) async {
        final refreshed = await _getCategories(const NoParams());
        refreshed.fold(
          (f) => emit(CategoryError(message: f.message)),
          (categories) => emit(CategorySuccess(categories: categories)),
        );
      },
    );
  }
}
```

- [ ] **Step 6: Run code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 7: Run test to verify it passes**

Run: `flutter test test/features/feature_catalog/presentation/bloc/category_bloc_test.dart`
Expected: ALL PASS

- [ ] **Step 8: Commit**

```bash
git add lib/features/feature_catalog/presentation/bloc/category_event.dart lib/features/feature_catalog/presentation/bloc/category_state.dart lib/features/feature_catalog/presentation/bloc/category_bloc.dart lib/features/feature_catalog/presentation/bloc/category_event.freezed.dart lib/features/feature_catalog/presentation/bloc/category_state.freezed.dart test/features/feature_catalog/presentation/bloc/category_bloc_test.dart
git commit -m "feat(catalog): add CategoryBloc with CRUD event handling"
```

---

### Task 14: Catalog — ProductBloc

**Files:**
- Create: `lib/features/feature_catalog/presentation/bloc/product_event.dart`
- Create: `lib/features/feature_catalog/presentation/bloc/product_state.dart`
- Create: `lib/features/feature_catalog/presentation/bloc/product_bloc.dart`
- Test: `test/features/feature_catalog/presentation/bloc/product_bloc_test.dart`

- [ ] **Step 1: Write failing test**

```dart
// test/features/feature_catalog/presentation/bloc/product_bloc_test.dart
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_products_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/update_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_event.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_state.dart';

class MockGetProducts extends Mock implements GetProductsUseCase {}
class MockCreateProduct extends Mock implements CreateProductUseCase {}
class MockUpdateProduct extends Mock implements UpdateProductUseCase {}
class MockDeleteProduct extends Mock implements DeleteProductUseCase {}

void main() {
  late MockGetProducts mockGet;
  late MockCreateProduct mockCreate;
  late MockUpdateProduct mockUpdate;
  late MockDeleteProduct mockDelete;

  const testProduct = Product(
    id: '1',
    name: 'Corte',
    ticketName: 'Corte',
    pvp: 15,
    ivaType: IvaType.general,
  );

  setUp(() {
    mockGet = MockGetProducts();
    mockCreate = MockCreateProduct();
    mockUpdate = MockUpdateProduct();
    mockDelete = MockDeleteProduct();

    registerFallbackValue(const GetProductsParams());
    registerFallbackValue(
      const CreateProductParams(name: '', pvp: 0, ivaType: IvaType.general),
    );
    registerFallbackValue(testProduct);
    registerFallbackValue('');
  });

  ProductBloc buildBloc() => ProductBloc(
        getProductsUseCase: mockGet,
        createProductUseCase: mockCreate,
        updateProductUseCase: mockUpdate,
        deleteProductUseCase: mockDelete,
      );

  group('ProductsLoadRequested', () {
    blocTest<ProductBloc, ProductState>(
      'emits [loading, success] when getProducts succeeds',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => const Right([testProduct]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const ProductsLoadRequested()),
      expect: () => [
        const ProductLoading(),
        const ProductSuccess(products: [testProduct]),
      ],
    );
  });

  group('ProductsRefreshRequested', () {
    blocTest<ProductBloc, ProductState>(
      'reloads all products',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => const Right([]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const ProductsRefreshRequested()),
      expect: () => [
        const ProductLoading(),
        const ProductSuccess(products: []),
      ],
    );
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/feature_catalog/presentation/bloc/product_bloc_test.dart`
Expected: FAIL

- [ ] **Step 3: Implement ProductEvent**

```dart
// lib/features/feature_catalog/presentation/bloc/product_event.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';

part 'product_event.freezed.dart';

@freezed
sealed class ProductEvent with _$ProductEvent {
  const factory ProductEvent.loadRequested({String? categoryId}) =
      ProductsLoadRequested;

  const factory ProductEvent.refreshRequested() = ProductsRefreshRequested;

  const factory ProductEvent.createRequested({
    required String name,
    String? ticketName,
    required double pvp,
    required IvaType ivaType,
    String? categoryId,
    String? imagePath,
    String? barcode,
  }) = ProductCreateRequested;

  const factory ProductEvent.updateRequested({
    required Product product,
  }) = ProductUpdateRequested;

  const factory ProductEvent.deleteRequested({
    required String productId,
  }) = ProductDeleteRequested;
}
```

- [ ] **Step 4: Implement ProductState**

```dart
// lib/features/feature_catalog/presentation/bloc/product_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';

part 'product_state.freezed.dart';

@freezed
sealed class ProductState with _$ProductState {
  const factory ProductState.initial() = ProductInitial;
  const factory ProductState.loading() = ProductLoading;
  const factory ProductState.success({
    required List<Product> products,
  }) = ProductSuccess;
  const factory ProductState.error({required String message}) = ProductError;
}
```

- [ ] **Step 5: Implement ProductBloc**

```dart
// lib/features/feature_catalog/presentation/bloc/product_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_products_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/update_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_event.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc({
    required GetProductsUseCase getProductsUseCase,
    required CreateProductUseCase createProductUseCase,
    required UpdateProductUseCase updateProductUseCase,
    required DeleteProductUseCase deleteProductUseCase,
  })  : _getProducts = getProductsUseCase,
        _createProduct = createProductUseCase,
        _updateProduct = updateProductUseCase,
        _deleteProduct = deleteProductUseCase,
        super(const ProductInitial()) {
    on<ProductsLoadRequested>(_onLoad);
    on<ProductsRefreshRequested>(_onRefresh);
    on<ProductCreateRequested>(_onCreate);
    on<ProductUpdateRequested>(_onUpdate);
    on<ProductDeleteRequested>(_onDelete);
  }

  final GetProductsUseCase _getProducts;
  final CreateProductUseCase _createProduct;
  final UpdateProductUseCase _updateProduct;
  final DeleteProductUseCase _deleteProduct;

  String? _currentCategoryFilter;

  Future<void> _onLoad(
    ProductsLoadRequested event,
    Emitter<ProductState> emit,
  ) async {
    _currentCategoryFilter = event.categoryId;
    await _loadProducts(emit);
  }

  Future<void> _onRefresh(
    ProductsRefreshRequested event,
    Emitter<ProductState> emit,
  ) async {
    await _loadProducts(emit);
  }

  Future<void> _onCreate(
    ProductCreateRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    final result = await _createProduct(
      CreateProductParams(
        name: event.name,
        ticketName: event.ticketName,
        pvp: event.pvp,
        ivaType: event.ivaType,
        categoryId: event.categoryId,
        imagePath: event.imagePath,
        barcode: event.barcode,
      ),
    );
    await result.fold(
      (f) async => emit(ProductError(message: f.message)),
      (_) async => _loadProducts(emit),
    );
  }

  Future<void> _onUpdate(
    ProductUpdateRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    final result = await _updateProduct(event.product);
    await result.fold(
      (f) async => emit(ProductError(message: f.message)),
      (_) async => _loadProducts(emit),
    );
  }

  Future<void> _onDelete(
    ProductDeleteRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    final result = await _deleteProduct(event.productId);
    await result.fold(
      (f) async => emit(ProductError(message: f.message)),
      (_) async => _loadProducts(emit),
    );
  }

  Future<void> _loadProducts(Emitter<ProductState> emit) async {
    emit(const ProductLoading());
    final result = await _getProducts(
      GetProductsParams(categoryId: _currentCategoryFilter),
    );
    result.fold(
      (f) => emit(ProductError(message: f.message)),
      (products) => emit(ProductSuccess(products: products)),
    );
  }
}
```

- [ ] **Step 6: Run code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 7: Run test to verify it passes**

Run: `flutter test test/features/feature_catalog/presentation/bloc/product_bloc_test.dart`
Expected: ALL PASS

- [ ] **Step 8: Commit**

```bash
git add lib/features/feature_catalog/presentation/bloc/ test/features/feature_catalog/presentation/bloc/product_bloc_test.dart
git commit -m "feat(catalog): add ProductBloc with CRUD and refresh support"
```

---

### Task 15: Catalog — DI Registration + Routes

**Files:**
- Create: `lib/features/feature_catalog/di/catalog_injection.dart`
- Create: `lib/features/feature_catalog/routes/catalog_routes.dart`
- Modify: `lib/app/di/injection.dart`
- Modify: `lib/app/router/app_router.dart`

- [ ] **Step 1: Create catalog DI registration**

```dart
// lib/features/feature_catalog/di/catalog_injection.dart
import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/features/feature_catalog/data/datasources/category_dao.dart';
import 'package:mollar_tpv/features/feature_catalog/data/datasources/product_dao.dart';
import 'package:mollar_tpv/features/feature_catalog/data/repositories/category_repository_impl.dart';
import 'package:mollar_tpv/features/feature_catalog/data/repositories/product_repository_impl.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_categories_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_product_by_barcode_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_products_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/update_category_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/update_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_bloc.dart';

/// Registers all catalog feature dependencies in the service locator.
///
/// Registration order: DAOs -> Repositories -> Use Cases -> BLoCs.
void registerCatalogFeature(GetIt sl) {
  sl
    // --- DAOs ---
    ..registerLazySingleton(() => CategoryDao(sl()))
    ..registerLazySingleton(() => ProductDao(sl()))

    // --- Repositories (registered against core interfaces) ---
    ..registerLazySingleton<CategoryRepository>(
      () => CategoryRepositoryImpl(categoryDao: sl()),
    )
    ..registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl(productDao: sl()),
    )

    // --- Use Cases ---
    ..registerLazySingleton(() => GetCategoriesUseCase(sl()))
    ..registerLazySingleton(() => CreateCategoryUseCase(sl()))
    ..registerLazySingleton(() => UpdateCategoryUseCase(sl()))
    ..registerLazySingleton(() => DeleteCategoryUseCase(sl()))
    ..registerLazySingleton(() => GetProductsUseCase(sl()))
    ..registerLazySingleton(() => CreateProductUseCase(sl()))
    ..registerLazySingleton(() => UpdateProductUseCase(sl()))
    ..registerLazySingleton(() => DeleteProductUseCase(sl()))
    ..registerLazySingleton(() => GetProductByBarcodeUseCase(sl()))

    // --- BLoCs (factory: new instance per screen) ---
    ..registerFactory(
      () => CategoryBloc(
        getCategoriesUseCase: sl(),
        createCategoryUseCase: sl(),
        updateCategoryUseCase: sl(),
        deleteCategoryUseCase: sl(),
      ),
    )
    ..registerFactory(
      () => ProductBloc(
        getProductsUseCase: sl(),
        createProductUseCase: sl(),
        updateProductUseCase: sl(),
        deleteProductUseCase: sl(),
      ),
    );
}
```

- [ ] **Step 2: Create catalog routes**

```dart
// lib/features/feature_catalog/routes/catalog_routes.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/category_event.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_bloc.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/bloc/product_event.dart';
import 'package:mollar_tpv/features/feature_catalog/presentation/pages/catalog_page.dart';

/// Route definitions for the catalog feature.
abstract final class CatalogRoutes {
  static const String basePath = '/catalog';
  static const String catalogName = 'catalog';

  static List<RouteBase> get routes => [
        GoRoute(
          path: basePath,
          name: catalogName,
          builder: (context, state) {
            return MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => GetIt.instance<CategoryBloc>()
                    ..add(const CategoriesLoadRequested()),
                ),
                BlocProvider(
                  create: (_) => GetIt.instance<ProductBloc>()
                    ..add(const ProductsLoadRequested()),
                ),
              ],
              child: const CatalogPage(),
            );
          },
        ),
      ];
}
```

- [ ] **Step 3: Update app DI to register catalog**

Modify `lib/app/di/injection.dart`:
- Add import: `import 'package:mollar_tpv/features/feature_catalog/di/catalog_injection.dart';`
- Replace `// registerCatalogFeature(sl);` with `registerCatalogFeature(sl);`

- [ ] **Step 4: Update app router to include catalog routes**

Modify `lib/app/router/app_router.dart`:
- Add import: `import 'package:mollar_tpv/features/feature_catalog/routes/catalog_routes.dart';`
- Replace `// ...CatalogRoutes.routes,` with `...CatalogRoutes.routes,`

- [ ] **Step 5: Create placeholder CatalogPage** (minimal, to be fleshed out in Task 16)

```dart
// lib/features/feature_catalog/presentation/pages/catalog_page.dart
import 'package:flutter/material.dart';

/// Placeholder catalog page — full implementation in Task 16.
class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catalog')),
      body: const Center(child: Text('Catalog — coming next')),
    );
  }
}
```

- [ ] **Step 6: Verify compilation**

Run: `flutter analyze`

- [ ] **Step 7: Commit**

```bash
git add lib/features/feature_catalog/di/catalog_injection.dart lib/features/feature_catalog/routes/catalog_routes.dart lib/features/feature_catalog/presentation/pages/catalog_page.dart lib/app/di/injection.dart lib/app/router/app_router.dart
git commit -m "feat(catalog): wire DI registration, routing, and placeholder page"
```

---

### Task 16: Catalog — CatalogPage UI

**Files:**
- Modify: `lib/features/feature_catalog/presentation/pages/catalog_page.dart`

This is the main catalog management page. It uses a tab layout: Categories tab and Products tab. Categories show a color-coded grid. Products show a list filterable by category. Both tabs have FABs for creating new items and support edit/delete.

- [ ] **Step 1: Implement full CatalogPage**

Replace the placeholder with the full implementation. The page should:

1. Use `DefaultTabController` with two tabs: "Categories" and "Products"
2. **Categories tab:**
   - `BlocBuilder<CategoryBloc, CategoryState>` renders a grid of color-coded category cards
   - Each card shows the category name on its color background
   - Long press to edit, swipe to delete (with confirmation dialog offering "Remove category only" vs "Remove category and products")
   - FAB to add new category (dialog with name field + color picker)
3. **Products tab:**
   - `BlocBuilder<ProductBloc, ProductState>` renders a list of products
   - Optional category filter dropdown at the top
   - Each product shows name, ticketName, PVP, IVA type
   - Long press to edit, swipe to delete
   - FAB to add new product (form with name, ticketName optional, PVP, IVA dropdown, category dropdown, barcode optional)
4. **BLoC coordination:** `BlocListener<CategoryBloc, CategoryState>` on the page level dispatches `ProductsRefreshRequested` to `ProductBloc` when categories change

**Note:** This is intentionally left as a description rather than full code because the UI is the most likely part to need iteration with the user. The implementer should follow Material Design 3 patterns consistent with the existing `IssueInvoicePage` and the project's `AppTheme`.

- [ ] **Step 2: Verify it compiles and renders**

Run: `flutter analyze`
Run: `flutter run` (manual visual check on device/emulator)

- [ ] **Step 3: Commit**

```bash
git add lib/features/feature_catalog/presentation/pages/catalog_page.dart
git commit -m "feat(catalog): implement CatalogPage with category and product management UI"
```

---

### Task 17: Update Invoice Feature — Remove customerName, Add Product Snapshot

**Files:**
- Modify: `lib/features/feature_invoice/domain/entities/invoice.dart`
- Modify: `lib/features/feature_invoice/domain/repositories/invoice_repository.dart`
- Modify: `lib/features/feature_invoice/domain/usecases/issue_invoice_use_case.dart`
- Modify: `lib/features/feature_invoice/data/tables/invoice_tables.dart`
- Modify: `lib/features/feature_invoice/data/datasources/invoice_dao.dart`
- Modify: `lib/features/feature_invoice/data/repositories/invoice_repository_impl.dart`
- Modify: `lib/features/feature_invoice/presentation/bloc/invoice_event.dart`
- Modify: `lib/features/feature_invoice/presentation/bloc/invoice_bloc.dart`
- Modify: `lib/features/feature_invoice/presentation/pages/issue_invoice_page.dart`
- Modify: `lib/features/feature_invoice/presentation/pages/issue_invoice_page_preview.dart`

- [ ] **Step 1: Update Invoice entity**

In `invoice.dart`:
- Remove `customerName` from `Invoice` factory constructor
- Add `productId` (String?), `ivaType` (IvaType) to `InvoiceLineItem`
- Keep `totalPrice` getter as `quantity * unitPrice` (unitPrice is tax-inclusive from PVP)
- Add import for `IvaType`

```dart
// Updated InvoiceLineItem
@freezed
abstract class InvoiceLineItem with _$InvoiceLineItem {
  const factory InvoiceLineItem({
    String? productId,
    required String description,
    required int quantity,
    required double unitPrice,
    required IvaType ivaType,
  }) = _InvoiceLineItem;

  const InvoiceLineItem._();

  double get totalPrice => quantity * unitPrice;
}

// Updated Invoice
@freezed
abstract class Invoice with _$Invoice {
  const factory Invoice({
    required String id,
    required List<InvoiceLineItem> lineItems,
    required DateTime issuedAt,
    required InvoiceStatus status,
  }) = _Invoice;

  const Invoice._();

  double get totalAmount => lineItems.fold<double>(
        0,
        (sum, item) => sum + item.totalPrice,
      );
}
```

- [ ] **Step 2: Update InvoiceRepository interface**

Remove `customerName` parameter, add `ivaType` to line items (already on entity — no method signature change needed since it takes `List<InvoiceLineItem>`).

```dart
abstract class InvoiceRepository {
  Future<Either<Failure, Invoice>> issueInvoice({
    required List<InvoiceLineItem> lineItems,
  });
}
```

- [ ] **Step 3: Update IssueInvoiceUseCase and Params**

Remove `customerName` from `IssueInvoiceParams` and the use case call.

- [ ] **Step 4: Update Drift tables**

In `invoice_tables.dart`:
- Remove `customerName` from `Invoices`
- Add `productId` (text, nullable) and `ivaType` (text) to `InvoiceLineItems`

- [ ] **Step 5: Update InvoiceDao**

Remove `customerName` from `insertInvoiceWithItems`. Add `productId` and `ivaType` to line item insertion.

- [ ] **Step 6: Update InvoiceRepositoryImpl**

Remove all `customerName` references. Map `productId` and `ivaType` in both directions.

- [ ] **Step 7: Update InvoiceEvent**

Remove `customerName` from `InvoiceIssuePressed`.

- [ ] **Step 8: Update InvoiceBloc**

Remove `customerName` from the `_onIssueInvoice` handler.

- [ ] **Step 9: Update IssueInvoicePage**

Remove `_customerNameCtrl`, its `TextFormField`, and the validator. Remove `customerName` from the `InvoiceIssuePressed` event dispatch. Also update `_addLineItem` to supply `ivaType` when constructing `InvoiceLineItem` — hardcode `IvaType.general` for now (will be driven by product selection when POS screen is built).

- [ ] **Step 10: Update IssueInvoicePagePreview**

Remove `customerName` from `_FakeInvoiceRepository` and the fake `Invoice` constructor.

- [ ] **Step 11: Run code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 12: Verify all tests pass**

Run: `flutter test`
Expected: ALL PASS

- [ ] **Step 13: Commit**

```bash
git add lib/features/feature_invoice/ lib/core/core_data/database/app_database.dart lib/core/core_data/database/app_database.g.dart
git commit -m "refactor(invoice): remove customerName, add productId and ivaType to line items"
```

---

### Task 18: Final Integration — Verify Everything Compiles and Runs

- [ ] **Step 1: Run full code generation**

Run: `dart run build_runner build --delete-conflicting-outputs`

- [ ] **Step 2: Run full analysis**

Run: `flutter analyze`
Expected: No errors

- [ ] **Step 3: Run all tests**

Run: `flutter test`
Expected: ALL PASS

- [ ] **Step 4: Run the app**

Run: `flutter run`
Verify: App launches, catalog route is accessible, categories and products can be created.

- [ ] **Step 5: Final commit if any fixes were needed**

```bash
git add -A
git commit -m "chore: final integration fixes for catalog feature"
```
