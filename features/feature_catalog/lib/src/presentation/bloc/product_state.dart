import 'package:equatable/equatable.dart';
import 'package:feature_catalog/src/presentation/bloc/category_state.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

enum ProductStatus { initial, loading, success, failure }

class ProductState extends Equatable {
  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.failure,
    this.lastAction,
  });

  final ProductStatus status;
  final List<Product> products;
  final Failure? failure;
  final CatalogAction? lastAction;

  bool get isLoading => status == ProductStatus.loading;
  bool get hasFailure => status == ProductStatus.failure && failure != null;

  ProductState copyWith({
    ProductStatus? status,
    List<Product>? products,
    Failure? Function()? failure,
    CatalogAction? Function()? lastAction,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      failure: failure != null ? failure() : this.failure,
      lastAction: lastAction != null ? lastAction() : this.lastAction,
    );
  }

  @override
  List<Object?> get props => [status, products, failure, lastAction];
}
