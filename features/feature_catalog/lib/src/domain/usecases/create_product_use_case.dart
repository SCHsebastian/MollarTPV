import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:uuid/uuid.dart';

enum ProductNameValidationError { empty }

enum ProductPriceValidationError { notPositive }

/// Creates a new product after applying business rules:
/// - Name must not be blank.
/// - PVP must be greater than zero.
/// - ticketName defaults to name when omitted or blank (used on receipts).
///
/// A [Uuid] can be injected for testing to produce deterministic IDs.
class CreateProductUseCase extends UseCase<Product, CreateProductParams> {
  CreateProductUseCase(this._repository, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();
  final ProductRepository _repository;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Product>> execute(CreateProductParams params) {
    if (params.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure(ProductNameValidationError.empty)),
      );
    }
    if (params.pvp <= 0) {
      return Future.value(
        const Left(ValidationFailure(ProductPriceValidationError.notPositive)),
      );
    }

    final ticketName = (params.ticketName?.trim().isNotEmpty ?? false)
        ? params.ticketName!.trim()
        : params.name.trim();

    final product = Product(
      id: _uuid.v4(),
      name: params.name.trim(),
      ticketName: ticketName,
      pvp: params.pvp,
      ivaType: params.ivaType,
      categoryId: params.categoryId,
      imagePath: params.imagePath,
      barcode: params.barcode,
    );

    return _repository.createProduct(product);
  }
}

/// Parameters required to create a new product.
class CreateProductParams {
  const CreateProductParams({
    required this.name,
    required this.pvp,
    required this.ivaType,
    this.ticketName,
    this.categoryId,
    this.imagePath,
    this.barcode,
  });

  final String name;
  final double pvp;
  final IvaType ivaType;
  final String? ticketName;
  final String? categoryId;
  final String? imagePath;
  final String? barcode;
}
