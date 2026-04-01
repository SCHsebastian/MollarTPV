import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:uuid/uuid.dart';

/// Creates a new complement after applying business rules:
/// - Name must not be blank (validated by [ComplementName]).
/// - Price must be positive (validated by [Money.createPositive]).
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
    final nameResult = ComplementName.create(params.name);
    if (nameResult.isLeft()) {
      return Future.value(Left(nameResult.getLeft().toNullable()!));
    }
    final name = nameResult.getOrElse((_) => throw StateError('validated'));

    final priceResult = Money.createPositive(params.price);
    if (priceResult.isLeft()) {
      return Future.value(Left(priceResult.getLeft().toNullable()!));
    }
    final price = priceResult.getOrElse((_) => throw StateError('validated'));

    // Money.createPositive allows zero; enforce strictly positive for
    // complement prices (a zero-price complement has no business meaning).
    if (price.isZero) {
      return Future.value(
        const Left(ValidationFailure(MoneyValidationError.negative)),
      );
    }

    final ticketName = params.ticketName.trim().isNotEmpty
        ? params.ticketName.trim()
        : name.value;

    final complement = Complement(
      id: _uuid.v4(),
      name: name,
      ticketName: ticketName,
      price: price,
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
