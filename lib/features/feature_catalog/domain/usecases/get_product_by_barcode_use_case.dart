import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';

/// Looks up a product by its barcode string.
///
/// Returns `null` on the Right side when no product matches, allowing the
/// caller to distinguish "found" from "not found" without treating the
/// absence as a failure.
class GetProductByBarcodeUseCase extends UseCase<Product?, String> {
  GetProductByBarcodeUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Product?>> call(String barcode) {
    return _repository.getProductByBarcode(barcode);
  }
}
