import 'package:feature_catalog/src/domain/usecases/create_product_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/delete_product_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_products_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/update_product_use_case.dart';
import 'package:feature_catalog/src/presentation/bloc/category_state.dart';
import 'package:feature_catalog/src/presentation/bloc/product_event.dart';
import 'package:feature_catalog/src/presentation/bloc/product_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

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
        super(const ProductState()) {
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
    emit(state.copyWith(status: ProductStatus.loading));

    final nameResult = ProductName.create(event.name);
    if (nameResult.isLeft()) {
      nameResult.fold(
        (f) => emit(
          state.copyWith(status: ProductStatus.failure, failure: () => f),
        ),
        (_) {},
      );
      return;
    }

    final pvpResult = Money.createPositive(event.pvp);
    if (pvpResult.isLeft()) {
      pvpResult.fold(
        (f) => emit(
          state.copyWith(status: ProductStatus.failure, failure: () => f),
        ),
        (_) {},
      );
      return;
    }

    final result = await _createProduct(
      CreateProductParams(
        name: nameResult.getOrElse((_) => throw StateError('validated above')),
        pvp: pvpResult.getOrElse((_) => throw StateError('validated above')),
        ivaType: event.ivaType,
        ticketName: event.ticketName,
        categoryId: event.categoryId,
        imagePath: event.imagePath,
        barcode: event.barcode,
      ),
    );
    await result.fold(
      (f) async => emit(
        state.copyWith(status: ProductStatus.failure, failure: () => f),
      ),
      (_) async => _loadProducts(emit, action: CatalogAction.created),
    );
  }

  Future<void> _onUpdate(
    ProductUpdateRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(status: ProductStatus.loading));
    final result = await _updateProduct(event.product);
    await result.fold(
      (f) async => emit(
        state.copyWith(status: ProductStatus.failure, failure: () => f),
      ),
      (_) async => _loadProducts(emit, action: CatalogAction.updated),
    );
  }

  Future<void> _onDelete(
    ProductDeleteRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(status: ProductStatus.loading));
    final result = await _deleteProduct(event.productId);
    await result.fold(
      (f) async => emit(
        state.copyWith(status: ProductStatus.failure, failure: () => f),
      ),
      (_) async => _loadProducts(emit, action: CatalogAction.deleted),
    );
  }

  Future<void> _loadProducts(
    Emitter<ProductState> emit, {
    CatalogAction? action,
  }) async {
    emit(
      state.copyWith(
        status: ProductStatus.loading,
        lastAction: () => null,
      ),
    );
    final result = await _getProducts(
      GetProductsParams(categoryId: _currentCategoryFilter),
    );
    result.fold(
      (f) => emit(
        state.copyWith(status: ProductStatus.failure, failure: () => f),
      ),
      (products) => emit(
        state.copyWith(
          status: ProductStatus.success,
          products: products,
          failure: () => null,
          lastAction: () => action,
        ),
      ),
    );
  }
}
