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
        pvp: event.pvp,
        ivaType: event.ivaType,
        ticketName: event.ticketName,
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
