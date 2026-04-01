import 'package:bloc_test/bloc_test.dart';
import 'package:feature_catalog/src/domain/usecases/create_product_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/delete_product_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_products_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/update_product_use_case.dart';
import 'package:feature_catalog/src/presentation/bloc/product_bloc.dart';
import 'package:feature_catalog/src/presentation/bloc/product_event.dart';
import 'package:feature_catalog/src/presentation/bloc/product_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class MockGetProducts extends Mock implements GetProductsUseCase {}

class MockCreateProduct extends Mock implements CreateProductUseCase {}

class MockUpdateProduct extends Mock implements UpdateProductUseCase {}

class MockDeleteProduct extends Mock implements DeleteProductUseCase {}

void main() {
  late MockGetProducts mockGet;
  late MockCreateProduct mockCreate;
  late MockUpdateProduct mockUpdate;
  late MockDeleteProduct mockDelete;

  final testProduct = Product(
    id: '1',
    name: ProductName.fromTrusted('Corte'),
    ticketName: 'Corte',
    pvp: Money.fromTrusted(15),
    ivaType: IvaType.general,
  );

  setUp(() {
    mockGet = MockGetProducts();
    mockCreate = MockCreateProduct();
    mockUpdate = MockUpdateProduct();
    mockDelete = MockDeleteProduct();

    registerFallbackValue(const GetProductsParams());
    registerFallbackValue(
      CreateProductParams(
        name: ProductName.fromTrusted('fallback'),
        pvp: Money.zero,
        ivaType: IvaType.general,
      ),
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
            .thenAnswer((_) async => Right([testProduct]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const ProductsLoadRequested()),
      expect: () => [
        const ProductState(status: ProductStatus.loading),
        ProductState(
          status: ProductStatus.success,
          products: [testProduct],
        ),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'emits [loading, failure] when getProducts fails',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => const Left(CacheFailure('db error')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const ProductsLoadRequested()),
      expect: () => [
        const ProductState(status: ProductStatus.loading),
        const ProductState(
          status: ProductStatus.failure,
          failure: CacheFailure('db error'),
        ),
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
        const ProductState(status: ProductStatus.loading),
        const ProductState(status: ProductStatus.success),
      ],
    );
  });
}
