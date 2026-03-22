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
