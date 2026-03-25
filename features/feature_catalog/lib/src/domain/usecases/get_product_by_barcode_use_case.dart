import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

/// Looks up a product by its barcode string.
///
/// Returns `null` on the Right side when no product matches, allowing the
/// caller to distinguish "found" from "not found" without treating the
/// absence as a failure.
class GetProductByBarcodeUseCase extends UseCase<Product?, String> {
  GetProductByBarcodeUseCase(this._repository);
  final ProductRepository _repository;

  @override
  Future<Either<Failure, Product?>> execute(String barcode) {
    return _repository.getProductByBarcode(barcode);
  }
}
