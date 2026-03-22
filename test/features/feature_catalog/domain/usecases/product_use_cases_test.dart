import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/create_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/delete_product_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_product_by_barcode_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/get_products_use_case.dart';
import 'package:mollar_tpv/features/feature_catalog/domain/usecases/update_product_use_case.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository mockRepo;

  setUp(() {
    mockRepo = MockProductRepository();
    registerFallbackValue(
      const Product(
        id: '',
        name: '',
        ticketName: '',
        pvp: 0,
        ivaType: IvaType.general,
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

    test('returns ValidationFailure when name is only whitespace', () async {
      final result = await useCase(
        const CreateProductParams(
          name: '   ',
          pvp: 10,
          ivaType: IvaType.general,
        ),
      );
      expect(result.isLeft(), isTrue);
    });

    test('returns ValidationFailure when pvp is zero', () async {
      final result = await useCase(
        const CreateProductParams(
          name: 'Test',
          pvp: 0,
          ivaType: IvaType.general,
        ),
      );
      expect(result.isLeft(), isTrue);
    });

    test('returns ValidationFailure when pvp is negative', () async {
      final result = await useCase(
        const CreateProductParams(
          name: 'Test',
          pvp: -5,
          ivaType: IvaType.general,
        ),
      );
      expect(result.isLeft(), isTrue);
    });

    test('defaults ticketName to name when not provided', () async {
      when(() => mockRepo.createProduct(any())).thenAnswer(
        (_) async => const Right(
          Product(
            id: 'id',
            name: 'Corte caballero',
            ticketName: 'Corte caballero',
            pvp: 15,
            ivaType: IvaType.general,
          ),
        ),
      );
      await useCase(
        const CreateProductParams(
          name: 'Corte caballero',
          pvp: 15,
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
        (_) async => const Right(
          Product(
            id: 'id',
            name: 'Corte caballero',
            ticketName: 'Corte cab.',
            pvp: 15,
            ivaType: IvaType.general,
          ),
        ),
      );
      await useCase(
        const CreateProductParams(
          name: 'Corte caballero',
          pvp: 15,
          ivaType: IvaType.general,
          ticketName: 'Corte cab.',
        ),
      );
      final captured =
          verify(() => mockRepo.createProduct(captureAny())).captured.single
              as Product;
      expect(captured.ticketName, 'Corte cab.');
    });

    test('trims name before passing to repository', () async {
      when(() => mockRepo.createProduct(any())).thenAnswer(
        (_) async => const Right(
          Product(
            id: 'id',
            name: 'Corte',
            ticketName: 'Corte',
            pvp: 15,
            ivaType: IvaType.general,
          ),
        ),
      );
      await useCase(
        const CreateProductParams(
          name: '  Corte  ',
          pvp: 15,
          ivaType: IvaType.general,
        ),
      );
      final captured =
          verify(() => mockRepo.createProduct(captureAny())).captured.single
              as Product;
      expect(captured.name, 'Corte');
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
      const product = Product(
        id: 'p-1',
        name: 'Café',
        ticketName: 'Café',
        pvp: 1.5,
        ivaType: IvaType.reducido,
      );
      when(() => mockRepo.getProductByBarcode('12345'))
          .thenAnswer((_) async => const Right(product));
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
    setUp(() => useCase = UpdateProductUseCase(mockRepo));

    test('returns ValidationFailure when name is empty', () async {
      const product = Product(
        id: 'p-1',
        name: '',
        ticketName: 'Something',
        pvp: 10,
        ivaType: IvaType.general,
      );
      final result = await useCase(product);
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('returns ValidationFailure when pvp is zero', () async {
      const product = Product(
        id: 'p-1',
        name: 'Corte',
        ticketName: 'Corte',
        pvp: 0,
        ivaType: IvaType.general,
      );
      final result = await useCase(product);
      expect(result.isLeft(), isTrue);
    });

    test('defaults ticketName to name when ticketName is blank', () async {
      const product = Product(
        id: 'p-1',
        name: 'Corte caballero',
        ticketName: '',
        pvp: 15,
        ivaType: IvaType.general,
      );
      when(() => mockRepo.updateProduct(any())).thenAnswer(
        (_) async => const Right(
          Product(
            id: 'p-1',
            name: 'Corte caballero',
            ticketName: 'Corte caballero',
            pvp: 15,
            ivaType: IvaType.general,
          ),
        ),
      );
      await useCase(product);
      final captured =
          verify(() => mockRepo.updateProduct(captureAny())).captured.single
              as Product;
      expect(captured.ticketName, 'Corte caballero');
    });

    test('preserves provided ticketName when not blank', () async {
      const product = Product(
        id: 'p-1',
        name: 'Corte caballero',
        ticketName: 'Corte cab.',
        pvp: 15,
        ivaType: IvaType.general,
      );
      when(() => mockRepo.updateProduct(any()))
          .thenAnswer((_) async => const Right(product));
      await useCase(product);
      final captured =
          verify(() => mockRepo.updateProduct(captureAny())).captured.single
              as Product;
      expect(captured.ticketName, 'Corte cab.');
    });
  });

  group('DeleteProductUseCase', () {
    late DeleteProductUseCase useCase;
    setUp(() => useCase = DeleteProductUseCase(mockRepo));

    test('delegates deletion to repository with given id', () async {
      when(() => mockRepo.deleteProduct('p-1'))
          .thenAnswer((_) async => const Right(unit));
      final result = await useCase('p-1');
      expect(result.isRight(), isTrue);
      verify(() => mockRepo.deleteProduct('p-1')).called(1);
    });
  });
}
