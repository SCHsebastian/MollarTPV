import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:uuid/uuid.dart';

enum ComplementNameValidationError { empty }

enum ComplementPriceValidationError { notPositive }

/// Creates a new complement after applying business rules:
/// - Name must not be blank.
/// - Price must be greater than zero.
/// - ticketName defaults to name when omitted or blank (used on receipts).
///
/// A [Uuid] can be injected for testing to produce deterministic IDs.
class CreateComplementUseCase
    extends UseCase<Complement, CreateComplementParams> {
  CreateComplementUseCase(this._repository, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();
  final ComplementRepository _repository;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Complement>> execute(CreateComplementParams params) {
    if (params.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure(ComplementNameValidationError.empty)),
      );
    }
    if (params.price <= 0) {
      return Future.value(
        const Left(ValidationFailure(ComplementPriceValidationError.notPositive)),
      );
    }

    final ticketName = params.ticketName.trim().isNotEmpty
        ? params.ticketName.trim()
        : params.name.trim();

    final complement = Complement(
      id: _uuid.v4(),
      name: params.name.trim(),
      ticketName: ticketName,
      price: params.price,
      categoryId: params.categoryId,
      sortOrder: params.sortOrder,
    );

    return _repository.createComplement(complement);
  }
}

/// Parameters required to create a new complement.
class CreateComplementParams {
  const CreateComplementParams({
    required this.name,
    required this.ticketName,
    required this.price,
    required this.categoryId,
    required this.sortOrder,
  });

  final String name;
  final String ticketName;
  final double price;
  final String categoryId;
  final int sortOrder;
}
