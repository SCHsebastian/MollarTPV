import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/product.dart';
import 'package:mollar_tpv/core/core_domain/enums/iva_type.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/product_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:uuid/uuid.dart';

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
  Future<Either<Failure, Product>> call(CreateProductParams params) {
    if (params.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('Product name cannot be empty')),
      );
    }
    if (params.pvp <= 0) {
      return Future.value(
        const Left(ValidationFailure('Price must be greater than zero')),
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
