import 'package:equatable/equatable.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

enum ProductStatus { initial, loading, success, failure }

class ProductState extends Equatable {
  const ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.failure,
  });

  final ProductStatus status;
  final List<Product> products;
  final Failure? failure;

  bool get isLoading => status == ProductStatus.loading;
  bool get hasFailure => status == ProductStatus.failure && failure != null;

  ProductState copyWith({
    ProductStatus? status,
    List<Product>? products,
    Failure? Function()? failure,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      failure: failure != null ? failure() : this.failure,
    );
  }

  @override
  List<Object?> get props => [status, products, failure];
}
