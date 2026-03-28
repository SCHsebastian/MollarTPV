import 'package:drift/native.dart';
import 'package:feature_catalog/src/data/datasources/catalog_database.dart';
import 'package:feature_catalog/src/data/datasources/product_dao.dart';
import 'package:feature_catalog/src/data/repositories/product_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

void main() {
  late CatalogDatabase db;
  late ProductDao productDao;
  late ProductRepositoryImpl repository;

  setUp(() {
    db = CatalogDatabase(NativeDatabase.memory());
    productDao = ProductDao(db);
    repository = ProductRepositoryImpl(productDao: productDao);
  });

  tearDown(() async {
    await db.close();
  });

  group('ProductRepositoryImpl', () {
    final product = Product(
      id: 'prod-1',
      name: ProductName.fromTrusted('Corte caballero'),
      ticketName: 'Corte cab.',
      pvp: Money.fromTrusted(15),
      ivaType: IvaType.general,
    );

    test('createProduct inserts and returns product', () async {
      final result = await repository.createProduct(product);

      result.fold(
        (Failure failure) =>
            fail('Expected Right, got Left: ${failure.message}'),
        (Product p) {
          expect(p.id, 'prod-1');
          expect(p.name.value, 'Corte caballero');
          expect(p.ivaType, IvaType.general);
        },
      );
    });

    test('getProducts returns all products', () async {
      await repository.createProduct(product);
      await repository.createProduct(
        product.copyWith(
          id: 'prod-2',
          name: ProductName.fromTrusted('Tinte'),
          ticketName: 'Tinte',
        ),
      );

      final result = await repository.getProducts();

      result.fold(
        (Failure failure) => fail('Expected Right'),
        (List<Product> products) => expect(products.length, 2),
      );
    });

    test(
        'getProducts filtered by categoryId returns only matching products',
        () async {
      await repository.createProduct(
        product.copyWith(categoryId: 'cat-1'),
      );
      await repository.createProduct(
        product.copyWith(
          id: 'prod-2',
          name: ProductName.fromTrusted('Tinte'),
          ticketName: 'Tinte',
          categoryId: 'cat-2',
        ),
      );

      final result = await repository.getProducts(categoryId: 'cat-1');

      result.fold(
        (Failure failure) => fail('Expected Right'),
        (List<Product> products) {
          expect(products.length, 1);
          expect(products.first.id, 'prod-1');
        },
      );
    });

    test('getProductById returns the correct product', () async {
      await repository.createProduct(product);

      final result = await repository.getProductById('prod-1');

      result.fold(
        (Failure failure) =>
            fail('Expected Right, got Left: ${failure.message}'),
        (Product p) {
          expect(p.id, 'prod-1');
          expect(p.pvp.value, 15);
          expect(p.ivaType, IvaType.general);
        },
      );
    });

    test('getProductById returns CacheFailure for missing id', () async {
      final result = await repository.getProductById('nonexistent');

      result.fold(
        (Failure failure) =>
            expect(failure.message, contains('not found')),
        (Product _) => fail('Expected Left, got Right'),
      );
    });

    test('getProductByBarcode returns matching product', () async {
      await repository.createProduct(
        product.copyWith(barcode: '8412345678901'),
      );

      final result = await repository.getProductByBarcode('8412345678901');

      result.fold(
        (Failure failure) => fail('Expected Right'),
        (Product? p) => expect(p?.barcode, '8412345678901'),
      );
    });

    test('getProductByBarcode returns null for no match', () async {
      final result = await repository.getProductByBarcode('0000000000000');

      result.fold(
        (Failure failure) => fail('Expected Right'),
        (Product? p) => expect(p, isNull),
      );
    });

    test('updateProduct persists updated fields', () async {
      await repository.createProduct(product);

      await repository.updateProduct(
        product.copyWith(
          name: ProductName.fromTrusted('Corte señora'),
          pvp: Money.fromTrusted(25),
        ),
      );

      final result = await repository.getProductById('prod-1');

      result.fold(
        (Failure failure) => fail('Expected Right'),
        (Product p) {
          expect(p.name.value, 'Corte señora');
          expect(p.pvp.value, 25);
        },
      );
    });

    test('deleteProduct removes product', () async {
      await repository.createProduct(product);
      await repository.deleteProduct('prod-1');

      final result = await repository.getProducts();
      result.fold(
        (Failure failure) => fail('Expected Right'),
        (List<Product> products) => expect(products, isEmpty),
      );
    });
  });
}
