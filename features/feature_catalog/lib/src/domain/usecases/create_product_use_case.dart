import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:uuid/uuid.dart';

/// Creates a new product.
///
/// Validation is handled by [ProductName] and [Money] value objects —
/// the caller must construct them before dispatching.
/// [ticketName] defaults to [ProductName.value] when omitted or blank.
///
/// A [Uuid] can be injected for testing to produce deterministic IDs.
class CreateProductUseCase extends UseCase<Product, CreateProductParams> {
  CreateProductUseCase(
    this._repository, {
    required EventBus eventBus,
    Uuid? uuid,
  })  : _eventBus = eventBus,
        _uuid = uuid ?? const Uuid();
  final ProductRepository _repository;
  final EventBus _eventBus;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Product>> execute(CreateProductParams params) async {
    final ticketName = (params.ticketName?.trim().isNotEmpty ?? false)
        ? params.ticketName!.trim()
        : params.name.value;

    final product = Product(
      id: _uuid.v4(),
      name: params.name,
      ticketName: ticketName,
      pvp: params.pvp,
      ivaType: params.ivaType,
      categoryId: params.categoryId,
      imagePath: params.imagePath,
      barcode: params.barcode,
    );

    final result = await _repository.createProduct(product);
    await result.fold(
      (_) async {},
      (created) async => _eventBus.publish(
        ProductCreated(
          productId: created.id,
          productName: created.name.value,
          pvp: created.pvp.value,
        ),
      ),
    );
    return result;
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

  final ProductName name;
  final Money pvp;
  final IvaType ivaType;
  final String? ticketName;
  final String? categoryId;
  final String? imagePath;
  final String? barcode;
}
