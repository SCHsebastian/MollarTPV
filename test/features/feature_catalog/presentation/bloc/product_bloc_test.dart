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

    blocTest<ProductBloc, ProductState>(
      'emits [loading, error] when getProducts fails',
      setUp: () {
        when(() => mockGet(any()))
            .thenAnswer((_) async => const Left(CacheFailure('db error')));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const ProductsLoadRequested()),
      expect: () => [
        const ProductLoading(),
        const ProductError(message: 'db error'),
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
