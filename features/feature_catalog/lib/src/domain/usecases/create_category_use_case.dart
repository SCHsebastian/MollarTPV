import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:uuid/uuid.dart';

/// Creates a new category after validating the name is not blank.
///
/// A [Uuid] can be injected for testing to produce deterministic IDs.
class CreateCategoryUseCase extends UseCase<Category, CreateCategoryParams> {
  CreateCategoryUseCase(
    this._repository, {
    required EventBus eventBus,
    Uuid? uuid,
  })  : _eventBus = eventBus,
        _uuid = uuid ?? const Uuid();
  final CategoryRepository _repository;
  final EventBus _eventBus;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Category>> execute(
    CreateCategoryParams params,
  ) async {
    final nameResult = CategoryName.create(params.name);
    if (nameResult.isLeft()) {
      return Left(nameResult.getLeft().toNullable()!);
    }
    final name = nameResult.getOrElse((_) => throw StateError('validated'));

    final category = Category(
      id: _uuid.v4(),
      name: name,
      color: params.color,
      imagePath: params.imagePath,
    );

    final result = await _repository.createCategory(category);
    await result.fold(
      (_) async {},
      (created) async => _eventBus.publish(
        CategoryCreated(
          categoryId: created.id,
          categoryName: created.name.value,
        ),
      ),
    );
    return result;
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
