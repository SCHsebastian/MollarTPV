import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/entities/category.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/core_domain/repositories/category_repository.dart';
import 'package:mollar_tpv/core/core_domain/usecases/use_case.dart';
import 'package:uuid/uuid.dart';

/// Creates a new category after validating the name is not blank.
///
/// A [Uuid] can be injected for testing to produce deterministic IDs.
class CreateCategoryUseCase extends UseCase<Category, CreateCategoryParams> {
  CreateCategoryUseCase(this._repository, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();
  final CategoryRepository _repository;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Category>> call(CreateCategoryParams params) {
    if (params.name.trim().isEmpty) {
      return Future.value(
        const Left(ValidationFailure('Category name cannot be empty')),
      );
    }

    final category = Category(
      id: _uuid.v4(),
      name: params.name.trim(),
      color: params.color,
      imagePath: params.imagePath,
    );

    return _repository.createCategory(category);
  }
}

/// Parameters required to create a new category.
class CreateCategoryParams {
  const CreateCategoryParams({
    required this.name,
    required this.color,
    this.imagePath,
  });

  final String name;
  final int color;
  final String? imagePath;
}
