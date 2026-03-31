import 'package:feature_catalog/src/domain/usecases/create_product_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/delete_product_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_product_by_barcode_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_products_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/update_product_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class MockProductRepository extends Mock implements ProductRepository {}

class MockEventBus extends Mock implements EventBus {}

void main() {
  late MockProductRepository mockRepo;
  late MockEventBus mockEventBus;

  setUp(() {
    mockRepo = MockProductRepository();
    mockEventBus = MockEventBus();
    registerFallbackValue(
      Product(
        id: '',
        name: ProductName.fromTrusted('fallback'),
        ticketName: '',
        pvp: Money.zero,
        ivaType: IvaType.general,
      ),
    );
    registerFallbackValue(
      ProductCreated(productId: '', productName: '', pvp: 0),
    );
  });

  group('CreateProductUseCase', () {
    late CreateProductUseCase useCase;
    setUp(() {
      useCase = CreateProductUseCase(mockRepo, eventBus: mockEventBus);
      when(() => mockEventBus.publish(any())).thenAnswer((_) async {});
    });

    test('delegates to repository with valid VOs', () async {
      when(() => mockRepo.createProduct(any())).thenAnswer(
        (_) async => Right(
          Product(
            id: 'id',
            name: ProductName.fromTrusted('Corte caballero'),
            ticketName: 'Corte caballero',
            pvp: Money.fromTrusted(15),
            ivaType: IvaType.general,
          ),
        ),
      );
      final result = await useCase(
        CreateProductParams(
          name: ProductName.fromTrusted('Corte caballero'),
          pvp: Money.fromTrusted(15),
          ivaType: IvaType.general,
        ),
      );
      expect(result.isRight(), isTrue);
    });

    test('publishes ProductCreated event on success', () async {
      when(() => mockRepo.createProduct(any())).thenAnswer(
        (_) async => Right(
          Product(
            id: 'id',
            name: ProductName.fromTrusted('Corte caballero'),
            ticketName: 'Corte caballero',
            pvp: Money.fromTrusted(15),
            ivaType: IvaType.general,
          ),
        ),
      );
      await useCase(
        CreateProductParams(
          name: ProductName.fromTrusted('Corte caballero'),
          pvp: Money.fromTrusted(15),
          ivaType: IvaType.general,
        ),
      );
      final captured =
          verify(() => mockEventBus.publish(captureAny())).captured.single;
      expect(captured, isA<ProductCreated>());
      final event = captured as ProductCreated;
      expect(event.productName, 'Corte caballero');
      expect(event.pvp, 15.0);
    });

    test('defaults ticketName to name when not provided', () async {
      when(() => mockRepo.createProduct(any())).thenAnswer(
        (_) async => Right(
          Product(
            id: 'id',
            name: ProductName.fromTrusted('Corte caballero'),
            ticketName: 'Corte caballero',
            pvp: Money.fromTrusted(15),
            ivaType: IvaType.general,
          ),
        ),
      );
      await useCase(
        CreateProductParams(
          name: ProductName.fromTrusted('Corte caballero'),
          pvp: Money.fromTrusted(15),
          ivaType: IvaType.general,
        ),
      );
      final captured =
          verify(() => mockRepo.createProduct(captureAny())).captured.single
              as Product;
      expect(captured.ticketName, 'Corte caballero');
    });

    test('uses provided ticketName when given', () async {
      when(() => mockRepo.createProduct(any())).thenAnswer(
        (_) async => Right(
          Product(
            id: 'id',
            name: ProductName.fromTrusted('Corte caballero'),
            ticketName: 'Corte cab.',
            pvp: Money.fromTrusted(15),
            ivaType: IvaType.general,
          ),
        ),
      );
      await useCase(
        CreateProductParams(
          name: ProductName.fromTrusted('Corte caballero'),
          pvp: Money.fromTrusted(15),
          ivaType: IvaType.general,
          ticketName: 'Corte cab.',
        ),
      );
      final captured =
          verify(() => mockRepo.createProduct(captureAny())).captured.single
              as Product;
      expect(captured.ticketName, 'Corte cab.');
    });
  });

  group('ProductName VO validation', () {
    test('rejects empty name', () {
      final result = ProductName.create('');
      expect(result.isLeft(), isTrue);
    });

    test('rejects whitespace-only name', () {
      final result = ProductName.create('   ');
      expect(result.isLeft(), isTrue);
    });

    test('trims name', () {
      final result = ProductName.create('  Corte  ');
      result.fold(
        (_) => fail('Expected Right'),
        (name) => expect(name.value, 'Corte'),
      );
    });
  });

  group('Money VO validation', () {
    test('rejects negative price via createPositive', () {
      final result = Money.createPositive(-5);
      expect(result.isLeft(), isTrue);
    });

    test('create allows negative (for rectificativa totals)', () {
      final result = Money.create(-5);
      expect(result.isRight(), isTrue);
    });

    test('accepts zero price', () {
      final result = Money.create(0);
      expect(result.isRight(), isTrue);
    });
  });

  group('GetProductsUseCase', () {
    late GetProductsUseCase useCase;
    setUp(() => useCase = GetProductsUseCase(mockRepo));

    test('returns all products when no category filter', () async {
      when(() => mockRepo.getProducts())
          .thenAnswer((_) async => const Right([]));
      final result = await useCase(const GetProductsParams());
      expect(result.isRight(), isTrue);
      verify(() => mockRepo.getProducts()).called(1);
    });

    test('passes categoryId filter to repository', () async {
      when(() => mockRepo.getProducts(categoryId: 'cat-1'))
          .thenAnswer((_) async => const Right([]));
      await useCase(const GetProductsParams(categoryId: 'cat-1'));
      verify(() => mockRepo.getProducts(categoryId: 'cat-1')).called(1);
    });
  });

  group('GetProductByBarcodeUseCase', () {
    late GetProductByBarcodeUseCase useCase;
    setUp(() => useCase = GetProductByBarcodeUseCase(mockRepo));

    test('returns product when barcode matches', () async {
      final product = Product(
        id: 'p-1',
        name: ProductName.fromTrusted('Café'),
        ticketName: 'Café',
        pvp: Money.fromTrusted(1.5),
        ivaType: IvaType.reducido,
      );
      when(() => mockRepo.getProductByBarcode('12345'))
          .thenAnswer((_) async => Right(product));
      final result = await useCase('12345');
      result.fold(
        (_) => fail('Expected Right'),
        (p) => expect(p, product),
      );
    });

    test('returns null when no product matches barcode', () async {
      when(() => mockRepo.getProductByBarcode('99999'))
          .thenAnswer((_) async => const Right(null));
      final result = await useCase('99999');
      result.fold(
        (_) => fail('Expected Right'),
        (p) => expect(p, isNull),
      );
    });
  });

  group('UpdateProductUseCase', () {
    late UpdateProductUseCase useCase;
    setUp(() {
      useCase = UpdateProductUseCase(mockRepo, eventBus: mockEventBus);
      when(() => mockEventBus.publish(any())).thenAnswer((_) async {});
    });

    test('defaults ticketName to name when ticketName is blank', () async {
      final product = Product(
        id: 'p-1',
        name: ProductName.fromTrusted('Corte caballero'),
        ticketName: '',
        pvp: Money.fromTrusted(15),
        ivaType: IvaType.general,
      );
      when(() => mockRepo.updateProduct(any())).thenAnswer(
        (_) async => Right(
          product.copyWith(ticketName: 'Corte caballero'),
        ),
      );
      await useCase(product);
      final captured =
          verify(() => mockRepo.updateProduct(captureAny())).captured.single
              as Product;
      expect(captured.ticketName, 'Corte caballero');
    });

    test('publishes ProductUpdated event on success', () async {
      final product = Product(
        id: 'p-1',
        name: ProductName.fromTrusted('Corte caballero'),
        ticketName: 'Corte cab.',
        pvp: Money.fromTrusted(15),
        ivaType: IvaType.general,
      );
      when(() => mockRepo.updateProduct(any()))
          .thenAnswer((_) async => Right(product));
      await useCase(product);
      final captured =
          verify(() => mockEventBus.publish(captureAny())).captured.single;
      expect(captured, isA<ProductUpdated>());
    });
  });

  group('DeleteProductUseCase', () {
    late DeleteProductUseCase useCase;
    setUp(() {
      useCase = DeleteProductUseCase(mockRepo, eventBus: mockEventBus);
      when(() => mockEventBus.publish(any())).thenAnswer((_) async {});
    });

    test('delegates deletion to repository with given id', () async {
      when(() => mockRepo.deleteProduct('p-1'))
          .thenAnswer((_) async => const Right(unit));
      final result = await useCase('p-1');
      expect(result.isRight(), isTrue);
      verify(() => mockRepo.deleteProduct('p-1')).called(1);
    });

    test('publishes ProductDeleted event on success', () async {
      when(() => mockRepo.deleteProduct('p-1'))
          .thenAnswer((_) async => const Right(unit));
      await useCase('p-1');
      final captured =
          verify(() => mockEventBus.publish(captureAny())).captured.single;
      expect(captured, isA<ProductDeleted>());
      expect((captured as ProductDeleted).productId, 'p-1');
    });
  });
}
