# SP8: Complements & Ad-Hoc Items — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add complement/add-on support per category and ad-hoc (free-form) items to the POS cart, with proper invoice line representation.

**Architecture:** Three layers of changes: (1) Domain entity + Drift table for complements in `mollar_catalog_domain` / `feature_catalog`, (2) CartItem refactor in `feature_pos` to support complements, ad-hoc items, and price overrides, (3) InvoiceLineItem gains `parentLineIndex` so complements become real invoice lines. POS flow gains a complement selection bottom sheet and an ad-hoc item entry sheet.

**Tech Stack:** Dart, Flutter, Drift, Freezed, flutter_bloc, fpdart, GetIt, go_router

---

## File Map

### New Files
| File | Responsibility |
|------|---------------|
| `core/mollar_catalog_domain/lib/src/entities/complement.dart` | Complement domain entity (Freezed) |
| `core/mollar_catalog_domain/lib/src/repositories/complement_repository.dart` | ComplementRepository interface |
| `features/feature_catalog/lib/src/data/datasources/complement_dao.dart` | Drift DAO for complements table |
| `features/feature_catalog/lib/src/data/repositories/complement_repository_impl.dart` | Repository implementation |
| `features/feature_catalog/lib/src/domain/usecases/get_complements_use_case.dart` | Get complements by category |
| `features/feature_catalog/lib/src/domain/usecases/create_complement_use_case.dart` | Create complement |
| `features/feature_catalog/lib/src/domain/usecases/update_complement_use_case.dart` | Update complement |
| `features/feature_catalog/lib/src/domain/usecases/delete_complement_use_case.dart` | Delete complement |
| `features/feature_pos/lib/src/presentation/widgets/complement_selection_sheet.dart` | Bottom sheet for selecting complements |
| `features/feature_pos/lib/src/presentation/widgets/adhoc_item_sheet.dart` | Bottom sheet for ad-hoc item entry |
| `features/feature_catalog/test/domain/usecases/complement_use_cases_test.dart` | Complement use case tests |
| `features/feature_pos/test/presentation/bloc/cart_bloc_complements_test.dart` | Cart bloc tests for complements + ad-hoc |

### Modified Files
| File | Changes |
|------|---------|
| `core/mollar_catalog_domain/lib/mollar_catalog_domain.dart` | Export complement entity + repository |
| `features/feature_catalog/lib/src/data/tables/catalog_tables.dart` | Add Complements table |
| `features/feature_catalog/lib/src/data/datasources/catalog_database.dart` | Add Complements to @DriftDatabase |
| `features/feature_catalog/lib/feature_catalog.dart` | Export complement DAO + database |
| `features/feature_catalog/lib/src/di/catalog_injection.dart` | Register complement DAO, repo, use cases |
| `features/feature_catalog/lib/src/presentation/pages/catalog_page.dart` | Add complements subsection to category form |
| `features/feature_pos/lib/src/domain/entities/cart_item.dart` | Add complements, ad-hoc fields, priceOverride |
| `features/feature_pos/lib/src/presentation/bloc/cart_event.dart` | New events: addProductWithComplements, addAdHocItem, removeComplement, overridePrice |
| `features/feature_pos/lib/src/presentation/bloc/cart_state.dart` | Update computed properties for new CartItem shape |
| `features/feature_pos/lib/src/presentation/bloc/cart_bloc.dart` | Handle new events, update checkout conversion |
| `features/feature_pos/lib/src/presentation/widgets/cart_panel.dart` | Render complement sub-lines, ad-hoc marker |
| `features/feature_pos/lib/src/presentation/widgets/product_grid.dart` | Pass category complements, trigger sheet |
| `features/feature_pos/lib/src/presentation/pages/pos_page.dart` | Wire complement data to product grid, add ad-hoc button |
| `features/feature_pos/lib/feature_pos.dart` | Export new widgets if needed |
| `core/mollar_invoice_domain/lib/src/entities/invoice.dart` | Add parentLineIndex to InvoiceLineItem |
| `features/feature_invoice/lib/src/data/tables/invoice_tables.dart` | Add parentLineIndex column to InvoiceLineItems |
| `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart` | Map parentLineIndex in insert/read |
| `app/lib/src/database/app_database.dart` | Add $ComplementsTable, bump schema version |
| `app/lib/src/di/injection.dart` | No changes (complement DI is inside registerCatalogFeature) |

---

## Task 1: Complement Domain Entity

**Files:**
- Create: `core/mollar_catalog_domain/lib/src/entities/complement.dart`
- Modify: `core/mollar_catalog_domain/lib/mollar_catalog_domain.dart`

- [ ] **Step 1: Create Complement entity**

```dart
// core/mollar_catalog_domain/lib/src/entities/complement.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'complement.freezed.dart';

@freezed
abstract class Complement with _$Complement {
  const factory Complement({
    required String id,
    required String name,
    required String ticketName,
    required double price,
    required String categoryId,
    required int sortOrder,
  }) = _Complement;
}
```

- [ ] **Step 2: Export from barrel**

Add to `core/mollar_catalog_domain/lib/mollar_catalog_domain.dart`:

```dart
export 'src/entities/complement.dart';
```

- [ ] **Step 3: Create ComplementRepository interface**

```dart
// core/mollar_catalog_domain/lib/src/repositories/complement_repository.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_catalog_domain/src/entities/complement.dart';

abstract class ComplementRepository {
  Future<Either<Failure, List<Complement>>> getComplementsByCategory(
    String categoryId,
  );
  Future<Either<Failure, Complement>> createComplement(Complement complement);
  Future<Either<Failure, Complement>> updateComplement(Complement complement);
  Future<Either<Failure, Unit>> deleteComplement(String id);
}
```

- [ ] **Step 4: Export repository from barrel**

Add to `core/mollar_catalog_domain/lib/mollar_catalog_domain.dart`:

```dart
export 'src/repositories/complement_repository.dart';
```

- [ ] **Step 5: Run code generation**

Run: `cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos run generate`

Expected: Freezed generates `complement.freezed.dart` without errors.

- [ ] **Step 6: Run analysis**

Run: `melos run analyze`

Expected: No errors.

- [ ] **Step 7: Commit**

```bash
git add core/mollar_catalog_domain/
git commit -m "feat(catalog-domain): add Complement entity and ComplementRepository interface"
```

---

## Task 2: Complements Drift Table

**Files:**
- Modify: `features/feature_catalog/lib/src/data/tables/catalog_tables.dart`
- Modify: `features/feature_catalog/lib/src/data/datasources/catalog_database.dart`
- Modify: `features/feature_catalog/lib/feature_catalog.dart`
- Modify: `app/lib/src/database/app_database.dart`

- [ ] **Step 1: Add Complements table to catalog_tables.dart**

Append after the Products table class in `features/feature_catalog/lib/src/data/tables/catalog_tables.dart`:

```dart
/// Drift table for persisting category complements (add-ons).
@DataClassName('ComplementRecord')
class Complements extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get ticketName => text()();
  RealColumn get price => real()();
  TextColumn get categoryId => text().references(Categories, #id)();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get deviceOrigin => text().withDefault(const Constant('D01'))();

  @override
  Set<Column> get primaryKey => {id};
}
```

- [ ] **Step 2: Add Complements to CatalogDatabase**

In `features/feature_catalog/lib/src/data/datasources/catalog_database.dart`, change the annotation:

```dart
@DriftDatabase(tables: [Categories, Products, Complements])
```

- [ ] **Step 3: Export catalog_tables from barrel**

Verify `features/feature_catalog/lib/feature_catalog.dart` already exports `src/data/tables/catalog_tables.dart`. It does — the `$ComplementsTable` will be available via this export.

- [ ] **Step 4: Add Complements table to AppDatabase**

In `app/lib/src/database/app_database.dart`, add after the products table:

```dart
// --- Catalog tables ---
late final $CategoriesTable categories = $CategoriesTable(this);
late final $ProductsTable products = $ProductsTable(this);
late final $ComplementsTable complements = $ComplementsTable(this);
```

Add `complements` to the `allSchemaEntities` list (after `products`):

```dart
categories,
products,
complements,
clients,
```

Bump schema version:

```dart
@override
int get schemaVersion => 7;
```

- [ ] **Step 5: Run code generation**

Run: `melos run generate`

Expected: Drift generates `catalog_database.g.dart` with `$ComplementsTable`, `ComplementRecord`, `ComplementsCompanion`.

- [ ] **Step 6: Run analysis**

Run: `melos run analyze`

Expected: No errors.

- [ ] **Step 7: Commit**

```bash
git add features/feature_catalog/lib/src/data/tables/catalog_tables.dart \
       features/feature_catalog/lib/src/data/datasources/catalog_database.dart \
       features/feature_catalog/lib/src/data/datasources/catalog_database.g.dart \
       app/lib/src/database/app_database.dart
git commit -m "feat(catalog): add Complements Drift table and wire into AppDatabase"
```

---

## Task 3: ComplementDao

**Files:**
- Create: `features/feature_catalog/lib/src/data/datasources/complement_dao.dart`

- [ ] **Step 1: Create ComplementDao**

```dart
// features/feature_catalog/lib/src/data/datasources/complement_dao.dart
import 'package:drift/drift.dart';
import 'package:feature_catalog/src/data/datasources/catalog_database.dart';

/// DAO for complement persistence operations.
///
/// Follows the same pattern as CategoryDao / ProductDao:
/// typed against [GeneratedDatabase] with manual table construction.
class ComplementDao {
  ComplementDao(this._db);

  final GeneratedDatabase _db;

  late final $ComplementsTable complements = $ComplementsTable(_db);
  late final $CategoriesTable categories = $CategoriesTable(_db);

  Future<List<ComplementRecord>> getComplementsByCategory(String categoryId) {
    return (_db.select(complements)
          ..where((t) => t.categoryId.equals(categoryId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  Future<ComplementRecord?> getComplementById(String id) {
    return (_db.select(complements)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> insertComplement(ComplementsCompanion companion) {
    return _db.into(complements).insert(companion);
  }

  Future<void> updateComplement(ComplementsCompanion companion) {
    return (_db.update(complements)
          ..where((t) => t.id.equals(companion.id.value)))
        .write(companion);
  }

  Future<void> deleteComplementById(String id) {
    return (_db.delete(complements)..where((t) => t.id.equals(id))).go();
  }

  /// Deletes all complements for a category (used when deleting a category).
  Future<void> deleteComplementsByCategory(String categoryId) {
    return (_db.delete(complements)
          ..where((t) => t.categoryId.equals(categoryId)))
        .go();
  }
}
```

- [ ] **Step 2: Run analysis**

Run: `melos run analyze`

Expected: No errors.

- [ ] **Step 3: Commit**

```bash
git add features/feature_catalog/lib/src/data/datasources/complement_dao.dart
git commit -m "feat(catalog): add ComplementDao for complement CRUD operations"
```

---

## Task 4: ComplementRepositoryImpl

**Files:**
- Create: `features/feature_catalog/lib/src/data/repositories/complement_repository_impl.dart`

- [ ] **Step 1: Create repository implementation**

```dart
// features/feature_catalog/lib/src/data/repositories/complement_repository_impl.dart
import 'package:drift/drift.dart';
import 'package:feature_catalog/src/data/datasources/catalog_database.dart';
import 'package:feature_catalog/src/data/datasources/complement_dao.dart';
import 'package:fpdart/fpdart.dart' hide id;
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class ComplementRepositoryImpl implements ComplementRepository {
  ComplementRepositoryImpl({required ComplementDao complementDao})
      : _dao = complementDao;

  final ComplementDao _dao;

  Complement _toDomain(ComplementRecord record) => Complement(
        id: record.id,
        name: record.name,
        ticketName: record.ticketName,
        price: record.price,
        categoryId: record.categoryId,
        sortOrder: record.sortOrder,
      );

  @override
  Future<Either<Failure, List<Complement>>> getComplementsByCategory(
    String categoryId,
  ) async {
    try {
      final records = await _dao.getComplementsByCategory(categoryId);
      return Right(records.map(_toDomain).toList());
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Complement>> createComplement(
    Complement complement,
  ) async {
    try {
      await _dao.insertComplement(
        ComplementsCompanion.insert(
          id: complement.id,
          name: complement.name,
          ticketName: complement.ticketName,
          price: complement.price,
          categoryId: complement.categoryId,
          sortOrder: Value(complement.sortOrder),
        ),
      );
      return Right(complement);
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Complement>> updateComplement(
    Complement complement,
  ) async {
    try {
      await _dao.updateComplement(
        ComplementsCompanion(
          id: Value(complement.id),
          name: Value(complement.name),
          ticketName: Value(complement.ticketName),
          price: Value(complement.price),
          categoryId: Value(complement.categoryId),
          sortOrder: Value(complement.sortOrder),
        ),
      );
      return Right(complement);
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteComplement(String id) async {
    try {
      await _dao.deleteComplementById(id);
      return const Right(unit);
    } on Exception catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }
}
```

- [ ] **Step 2: Run analysis**

Run: `melos run analyze`

Expected: No errors.

- [ ] **Step 3: Commit**

```bash
git add features/feature_catalog/lib/src/data/repositories/complement_repository_impl.dart
git commit -m "feat(catalog): add ComplementRepositoryImpl"
```

---

## Task 5: Complement Use Cases + Tests

**Files:**
- Create: `features/feature_catalog/lib/src/domain/usecases/get_complements_use_case.dart`
- Create: `features/feature_catalog/lib/src/domain/usecases/create_complement_use_case.dart`
- Create: `features/feature_catalog/lib/src/domain/usecases/update_complement_use_case.dart`
- Create: `features/feature_catalog/lib/src/domain/usecases/delete_complement_use_case.dart`
- Create: `features/feature_catalog/test/domain/usecases/complement_use_cases_test.dart`

- [ ] **Step 1: Write failing tests**

```dart
// features/feature_catalog/test/domain/usecases/complement_use_cases_test.dart
import 'package:feature_catalog/src/domain/usecases/create_complement_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/delete_complement_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_complements_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/update_complement_use_case.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class MockComplementRepository extends Mock implements ComplementRepository {}

void main() {
  late MockComplementRepository mockRepo;

  setUp(() {
    mockRepo = MockComplementRepository();
  });

  final complement = Complement(
    id: 'c1',
    name: 'Leche de avena',
    ticketName: 'Avena',
    price: 0.30,
    categoryId: 'cat1',
    sortOrder: 0,
  );

  group('GetComplementsUseCase', () {
    late GetComplementsUseCase useCase;

    setUp(() => useCase = GetComplementsUseCase(mockRepo));

    test('returns complements for a category', () async {
      when(() => mockRepo.getComplementsByCategory('cat1'))
          .thenAnswer((_) async => Right([complement]));

      final result = await useCase(
        const GetComplementsParams(categoryId: 'cat1'),
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (complements) => expect(complements, [complement]),
      );
    });

    test('returns failure on error', () async {
      when(() => mockRepo.getComplementsByCategory('cat1'))
          .thenAnswer((_) async => const Left(CacheFailure('db error')));

      final result = await useCase(
        const GetComplementsParams(categoryId: 'cat1'),
      );

      expect(result.isLeft(), isTrue);
    });
  });

  group('CreateComplementUseCase', () {
    late CreateComplementUseCase useCase;

    setUp(() => useCase = CreateComplementUseCase(mockRepo));

    test('creates complement with valid data', () async {
      when(() => mockRepo.createComplement(any()))
          .thenAnswer((_) async => Right(complement));

      final result = await useCase(
        CreateComplementParams(
          name: 'Leche de avena',
          ticketName: 'Avena',
          price: 0.30,
          categoryId: 'cat1',
          sortOrder: 0,
        ),
      );

      expect(result.isRight(), isTrue);
    });

    test('returns ValidationFailure when name is blank', () async {
      final result = await useCase(
        CreateComplementParams(
          name: '  ',
          ticketName: 'X',
          price: 0.30,
          categoryId: 'cat1',
          sortOrder: 0,
        ),
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('returns ValidationFailure when price is zero', () async {
      final result = await useCase(
        CreateComplementParams(
          name: 'Extra',
          ticketName: 'Extra',
          price: 0,
          categoryId: 'cat1',
          sortOrder: 0,
        ),
      );

      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('UpdateComplementUseCase', () {
    late UpdateComplementUseCase useCase;

    setUp(() => useCase = UpdateComplementUseCase(mockRepo));

    test('updates complement', () async {
      when(() => mockRepo.updateComplement(complement))
          .thenAnswer((_) async => Right(complement));

      final result = await useCase(complement);
      expect(result.isRight(), isTrue);
    });

    test('returns ValidationFailure when name is blank', () async {
      final result = await useCase(complement.copyWith(name: ''));
      expect(result.isLeft(), isTrue);
    });
  });

  group('DeleteComplementUseCase', () {
    late DeleteComplementUseCase useCase;

    setUp(() => useCase = DeleteComplementUseCase(mockRepo));

    test('deletes complement', () async {
      when(() => mockRepo.deleteComplement('c1'))
          .thenAnswer((_) async => const Right(unit));

      final result = await useCase('c1');
      expect(result.isRight(), isTrue);
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd /Users/sebastiancardona/Verifactu/mollar_tpv/features/feature_catalog && dart test test/domain/usecases/complement_use_cases_test.dart`

Expected: FAIL — use case files don't exist yet.

- [ ] **Step 3: Implement GetComplementsUseCase**

```dart
// features/feature_catalog/lib/src/domain/usecases/get_complements_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class GetComplementsParams {
  const GetComplementsParams({required this.categoryId});
  final String categoryId;
}

class GetComplementsUseCase
    extends UseCase<List<Complement>, GetComplementsParams> {
  GetComplementsUseCase(this._repository);

  final ComplementRepository _repository;

  @override
  Future<Either<Failure, List<Complement>>> execute(
    GetComplementsParams params,
  ) {
    return _repository.getComplementsByCategory(params.categoryId);
  }
}
```

- [ ] **Step 4: Implement CreateComplementUseCase**

```dart
// features/feature_catalog/lib/src/domain/usecases/create_complement_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:uuid/uuid.dart';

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

class CreateComplementUseCase
    extends UseCase<Complement, CreateComplementParams> {
  CreateComplementUseCase(this._repository, {Uuid? uuid})
      : _uuid = uuid ?? const Uuid();

  final ComplementRepository _repository;
  final Uuid _uuid;

  @override
  Future<Either<Failure, Complement>> execute(
    CreateComplementParams params,
  ) async {
    if (params.name.trim().isEmpty) {
      return const Left(
        ValidationFailure('Complement name cannot be blank.'),
      );
    }
    if (params.price <= 0) {
      return const Left(
        ValidationFailure('Complement price must be greater than zero.'),
      );
    }

    final complement = Complement(
      id: _uuid.v4(),
      name: params.name.trim(),
      ticketName: params.ticketName.trim().isEmpty
          ? params.name.trim()
          : params.ticketName.trim(),
      price: params.price,
      categoryId: params.categoryId,
      sortOrder: params.sortOrder,
    );

    return _repository.createComplement(complement);
  }
}
```

- [ ] **Step 5: Implement UpdateComplementUseCase**

```dart
// features/feature_catalog/lib/src/domain/usecases/update_complement_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class UpdateComplementUseCase extends UseCase<Complement, Complement> {
  UpdateComplementUseCase(this._repository);

  final ComplementRepository _repository;

  @override
  Future<Either<Failure, Complement>> execute(Complement complement) async {
    if (complement.name.trim().isEmpty) {
      return const Left(
        ValidationFailure('Complement name cannot be blank.'),
      );
    }
    if (complement.price <= 0) {
      return const Left(
        ValidationFailure('Complement price must be greater than zero.'),
      );
    }
    return _repository.updateComplement(complement);
  }
}
```

- [ ] **Step 6: Implement DeleteComplementUseCase**

```dart
// features/feature_catalog/lib/src/domain/usecases/delete_complement_use_case.dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class DeleteComplementUseCase extends UseCase<Unit, String> {
  DeleteComplementUseCase(this._repository);

  final ComplementRepository _repository;

  @override
  Future<Either<Failure, Unit>> execute(String id) {
    return _repository.deleteComplement(id);
  }
}
```

- [ ] **Step 7: Run tests to verify they pass**

Run: `cd /Users/sebastiancardona/Verifactu/mollar_tpv/features/feature_catalog && dart test test/domain/usecases/complement_use_cases_test.dart -v`

Expected: All 7 tests PASS.

- [ ] **Step 8: Commit**

```bash
git add features/feature_catalog/lib/src/domain/usecases/get_complements_use_case.dart \
       features/feature_catalog/lib/src/domain/usecases/create_complement_use_case.dart \
       features/feature_catalog/lib/src/domain/usecases/update_complement_use_case.dart \
       features/feature_catalog/lib/src/domain/usecases/delete_complement_use_case.dart \
       features/feature_catalog/test/domain/usecases/complement_use_cases_test.dart
git commit -m "feat(catalog): add complement use cases with tests"
```

---

## Task 6: Wire Complement DI

**Files:**
- Modify: `features/feature_catalog/lib/src/di/catalog_injection.dart`

- [ ] **Step 1: Register complement dependencies**

Add imports at top of `catalog_injection.dart`:

```dart
import 'package:feature_catalog/src/data/datasources/complement_dao.dart';
import 'package:feature_catalog/src/data/repositories/complement_repository_impl.dart';
import 'package:feature_catalog/src/domain/usecases/create_complement_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/delete_complement_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/get_complements_use_case.dart';
import 'package:feature_catalog/src/domain/usecases/update_complement_use_case.dart';
```

Add registrations inside the `registerCatalogFeature` function, after the ProductDao registration:

```dart
..registerLazySingleton(() => ComplementDao(sl<GeneratedDatabase>()))
```

After the ProductRepository registration:

```dart
..registerLazySingleton<ComplementRepository>(
  () => ComplementRepositoryImpl(complementDao: sl()),
)
```

After the GetProductByBarcodeUseCase registration:

```dart
..registerLazySingleton(() => GetComplementsUseCase(sl()))
..registerLazySingleton(() => CreateComplementUseCase(sl()))
..registerLazySingleton(() => UpdateComplementUseCase(sl()))
..registerLazySingleton(() => DeleteComplementUseCase(sl()))
```

- [ ] **Step 2: Run analysis**

Run: `melos run analyze`

Expected: No errors.

- [ ] **Step 3: Commit**

```bash
git add features/feature_catalog/lib/src/di/catalog_injection.dart
git commit -m "feat(catalog): wire complement DAO, repository, and use cases in DI"
```

---

## Task 7: InvoiceLineItem parentLineIndex

**Files:**
- Modify: `core/mollar_invoice_domain/lib/src/entities/invoice.dart`
- Modify: `features/feature_invoice/lib/src/data/tables/invoice_tables.dart`
- Modify: `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart`

- [ ] **Step 1: Add parentLineIndex to InvoiceLineItem entity**

In `core/mollar_invoice_domain/lib/src/entities/invoice.dart`, modify the `InvoiceLineItem` factory:

```dart
@freezed
abstract class InvoiceLineItem with _$InvoiceLineItem {
  const factory InvoiceLineItem({
    required String description,
    required int quantity,
    required double unitPrice,
    required IvaType ivaType,
    String? productId,
    /// Index of the parent line item. Null for normal items.
    /// Non-null for complement sub-lines (points to parent's index in the list).
    int? parentLineIndex,
  }) = _InvoiceLineItem;

  const InvoiceLineItem._();

  double get totalPrice => quantity * unitPrice;
}
```

- [ ] **Step 2: Add column to Drift table**

In `features/feature_invoice/lib/src/data/tables/invoice_tables.dart`, add to `InvoiceLineItems` class (after `productId`):

```dart
IntColumn get parentLineIndex => integer().nullable()();
```

- [ ] **Step 3: Update InvoiceDao insert to include parentLineIndex**

In `features/feature_invoice/lib/src/data/datasources/invoice_dao.dart`, in the `insertInvoiceWithDetails` method where line items are inserted, update the insert call:

```dart
// 4. Insert line items.
for (final item in items) {
  await _db.into(invoiceLineItems).insert(
    InvoiceLineItemsCompanion.insert(
      invoiceId: invoice.id,
      description: item.description,
      quantity: item.quantity,
      unitPrice: item.unitPrice,
      ivaType: item.ivaType,
      productId: Value(item.productId),
      parentLineIndex: Value(item.parentLineIndex),
    ),
  );
}
```

Note: The `LineItemRecord` from Drift codegen will automatically include `parentLineIndex`. Update any `LineItemRecord` → `InvoiceLineItem` mapping in `InvoiceRepositoryImpl` to include `parentLineIndex: record.parentLineIndex`.

- [ ] **Step 4: Run code generation**

Run: `melos run generate`

Expected: Drift and Freezed codegen succeeds.

- [ ] **Step 5: Run analysis and tests**

Run: `melos run analyze && melos run test`

Expected: All pass. Existing tests don't set `parentLineIndex` — it defaults to null, which is backwards-compatible.

- [ ] **Step 6: Commit**

```bash
git add core/mollar_invoice_domain/lib/src/entities/invoice.dart \
       core/mollar_invoice_domain/lib/src/entities/invoice.freezed.dart \
       features/feature_invoice/lib/src/data/tables/invoice_tables.dart \
       features/feature_invoice/lib/src/data/datasources/invoice_dao.dart \
       features/feature_invoice/lib/src/data/datasources/invoice_database.g.dart
git commit -m "feat(invoice): add parentLineIndex to InvoiceLineItem for complement sub-lines"
```

---

## Task 8: Refactor CartItem Entity

**Files:**
- Modify: `features/feature_pos/lib/src/domain/entities/cart_item.dart`

- [ ] **Step 1: Rewrite CartItem with complement and ad-hoc support**

```dart
// features/feature_pos/lib/src/domain/entities/cart_item.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';

part 'cart_item.freezed.dart';

/// A single item (or item group with complements) in the POS cart.
///
/// Three modes:
/// 1. **Catalog product**: [product] is set, ad-hoc fields are null.
/// 2. **Ad-hoc item**: [product] is null, [adHocName]/[adHocPrice]/[adHocIvaType] are set.
/// 3. **With complements**: [complements] is non-empty.
@freezed
abstract class CartItem with _$CartItem {
  const factory CartItem({
    /// The catalog product. Null for ad-hoc items.
    Product? product,

    /// Name for ad-hoc items (when product is null).
    String? adHocName,

    /// Price for ad-hoc items (when product is null).
    double? adHocPrice,

    /// IVA type for ad-hoc items (when product is null).
    IvaType? adHocIvaType,

    /// Optional price override for catalog products.
    /// When set, replaces product.pvp for this cart instance.
    double? priceOverride,

    required int quantity,

    /// Selected complements for this item. Empty = no extras.
    @Default([]) List<Complement> complements,
  }) = _CartItem;

  const CartItem._();

  /// Display name — product name or ad-hoc name.
  String get displayName => product?.name ?? adHocName ?? '';

  /// Effective unit price of the base item (before complements).
  double get unitPrice =>
      priceOverride ?? product?.pvp ?? adHocPrice ?? 0;

  /// IVA type — from product or ad-hoc.
  IvaType get ivaType =>
      product?.ivaType ?? adHocIvaType ?? IvaType.general;

  /// Sum of complement prices per unit.
  double get complementsUnitPrice =>
      complements.fold<double>(0, (sum, c) => sum + c.price);

  /// Total price per unit including complements.
  double get unitPriceWithComplements => unitPrice + complementsUnitPrice;

  /// Line total (tax-inclusive) — (base + complements) * quantity.
  double get lineTotal => unitPriceWithComplements * quantity;

  /// Tax amount for the entire group (base + complements).
  double get taxAmount =>
      lineTotal - (lineTotal / (1 + ivaType.rate / 100));

  /// Whether this is an ad-hoc (free-form) item.
  bool get isAdHoc => product == null;

  /// Whether this item has a price override.
  bool get hasPriceOverride => priceOverride != null;

  /// Unique key for cart deduplication.
  /// Catalog products without complements use productId.
  /// Ad-hoc items and items with complements are never deduplicated.
  String? get deduplicationKey =>
      product != null && complements.isEmpty ? product!.id : null;
}
```

- [ ] **Step 2: Run code generation**

Run: `cd /Users/sebastiancardona/Verifactu/mollar_tpv && melos run generate`

Expected: Freezed generates updated `cart_item.freezed.dart`.

- [ ] **Step 3: Run analysis**

Run: `melos run analyze`

Expected: Errors in cart_bloc.dart, cart_state.dart, cart_panel.dart where they access `item.product` directly. This is expected — we'll fix those in subsequent tasks.

- [ ] **Step 4: Commit**

```bash
git add features/feature_pos/lib/src/domain/entities/cart_item.dart \
       features/feature_pos/lib/src/domain/entities/cart_item.freezed.dart
git commit -m "feat(pos): refactor CartItem to support complements, ad-hoc items, and price overrides"
```

---

## Task 9: Update CartBloc Events + State

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/bloc/cart_event.dart`
- Modify: `features/feature_pos/lib/src/presentation/bloc/cart_state.dart`

- [ ] **Step 1: Add new events to cart_event.dart**

Add these event constructors inside the `CartEvent` sealed class:

```dart
/// Add a product with selected complements (always creates a new group).
const factory CartEvent.addProductWithComplements({
  required Product product,
  required List<Complement> complements,
}) = CartProductWithComplementsAdded;

/// Add an ad-hoc (free-form) item to the cart.
const factory CartEvent.addAdHocItem({
  required String name,
  required double price,
  required IvaType ivaType,
}) = CartAdHocItemAdded;

/// Remove a specific complement from a cart item by cart index.
const factory CartEvent.removeComplement({
  required int cartIndex,
  required String complementId,
}) = CartComplementRemoved;

/// Override the price of a cart item at a specific index.
const factory CartEvent.overridePrice({
  required int cartIndex,
  required double newPrice,
}) = CartPriceOverridden;

/// Remove a cart item by its index in the active order.
const factory CartEvent.removeItemAtIndex({
  required int cartIndex,
}) = CartItemAtIndexRemoved;

/// Increment quantity of a cart item by index.
const factory CartEvent.incrementItemAtIndex({
  required int cartIndex,
  required int step,
}) = CartItemAtIndexIncremented;

/// Decrement quantity of a cart item by index.
const factory CartEvent.decrementItemAtIndex({
  required int cartIndex,
  required int step,
}) = CartItemAtIndexDecremented;
```

Add import for `Complement`:

```dart
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
```

(Already imported for `Product`.)

- [ ] **Step 2: Update CartState computed properties**

In `cart_state.dart`, update the `taxBreakdown` getter to use the new CartItem API:

```dart
Map<IvaType, double> get taxBreakdown {
  final map = <IvaType, double>{};
  for (final item in items) {
    map.update(
      item.ivaType,
      (existing) => existing + item.taxAmount,
      ifAbsent: () => item.taxAmount,
    );
  }
  return map;
}
```

This already works because `item.ivaType` is the new getter on CartItem. But verify the import — `CartState` needs `IvaType` from `mollar_core`, which is already imported.

- [ ] **Step 3: Run code generation**

Run: `melos run generate`

Expected: Freezed regenerates event and state files.

- [ ] **Step 4: Commit**

```bash
git add features/feature_pos/lib/src/presentation/bloc/cart_event.dart \
       features/feature_pos/lib/src/presentation/bloc/cart_event.freezed.dart \
       features/feature_pos/lib/src/presentation/bloc/cart_state.dart \
       features/feature_pos/lib/src/presentation/bloc/cart_state.freezed.dart
git commit -m "feat(pos): add cart events for complements, ad-hoc items, and price override"
```

---

## Task 10: Update CartBloc Handlers + Checkout Conversion

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/bloc/cart_bloc.dart`

- [ ] **Step 1: Register new event handlers**

In the `CartBloc` constructor, add after the existing handler registrations:

```dart
on<CartProductWithComplementsAdded>(_onProductWithComplements);
on<CartAdHocItemAdded>(_onAdHocItemAdded);
on<CartComplementRemoved>(_onComplementRemoved);
on<CartPriceOverridden>(_onPriceOverridden);
on<CartItemAtIndexRemoved>(_onItemAtIndexRemoved);
on<CartItemAtIndexIncremented>(_onItemAtIndexIncremented);
on<CartItemAtIndexDecremented>(_onItemAtIndexDecremented);
```

- [ ] **Step 2: Update _onProductAdded for deduplication logic**

Replace the existing `_onProductAdded` method:

```dart
void _onProductAdded(
  CartProductAdded event,
  Emitter<CartState> emit,
) {
  final items = List<CartItem>.of(state.items);
  // Only deduplicate items without complements (deduplicationKey != null).
  final index = items.indexWhere(
    (i) => i.deduplicationKey != null &&
        i.deduplicationKey == event.product.id,
  );
  if (index >= 0) {
    items[index] = items[index].copyWith(
      quantity: items[index].quantity + 1,
    );
  } else {
    items.add(CartItem(product: event.product, quantity: 1));
  }
  emit(state.copyWith(
    orders: _updatedOrders(items),
    checkoutError: null,
    checkoutInvoiceId: null,
  ));
}
```

- [ ] **Step 3: Implement new handlers**

```dart
void _onProductWithComplements(
  CartProductWithComplementsAdded event,
  Emitter<CartState> emit,
) {
  final items = List<CartItem>.of(state.items);
  items.add(CartItem(
    product: event.product,
    quantity: 1,
    complements: event.complements,
  ));
  emit(state.copyWith(
    orders: _updatedOrders(items),
    checkoutError: null,
    checkoutInvoiceId: null,
  ));
}

void _onAdHocItemAdded(
  CartAdHocItemAdded event,
  Emitter<CartState> emit,
) {
  final items = List<CartItem>.of(state.items);
  items.add(CartItem(
    adHocName: event.name,
    adHocPrice: event.price,
    adHocIvaType: event.ivaType,
    quantity: 1,
  ));
  emit(state.copyWith(
    orders: _updatedOrders(items),
    checkoutError: null,
    checkoutInvoiceId: null,
  ));
}

void _onComplementRemoved(
  CartComplementRemoved event,
  Emitter<CartState> emit,
) {
  final items = List<CartItem>.of(state.items);
  if (event.cartIndex < 0 || event.cartIndex >= items.length) return;
  final item = items[event.cartIndex];
  final updatedComplements = item.complements
      .where((c) => c.id != event.complementId)
      .toList();
  items[event.cartIndex] = item.copyWith(complements: updatedComplements);
  emit(state.copyWith(orders: _updatedOrders(items)));
}

void _onPriceOverridden(
  CartPriceOverridden event,
  Emitter<CartState> emit,
) {
  final items = List<CartItem>.of(state.items);
  if (event.cartIndex < 0 || event.cartIndex >= items.length) return;
  items[event.cartIndex] = items[event.cartIndex].copyWith(
    priceOverride: event.newPrice,
  );
  emit(state.copyWith(orders: _updatedOrders(items)));
}

void _onItemAtIndexRemoved(
  CartItemAtIndexRemoved event,
  Emitter<CartState> emit,
) {
  final items = List<CartItem>.of(state.items);
  if (event.cartIndex < 0 || event.cartIndex >= items.length) return;
  items.removeAt(event.cartIndex);
  emit(state.copyWith(orders: _updatedOrders(items)));
}

void _onItemAtIndexIncremented(
  CartItemAtIndexIncremented event,
  Emitter<CartState> emit,
) {
  final items = List<CartItem>.of(state.items);
  if (event.cartIndex < 0 || event.cartIndex >= items.length) return;
  items[event.cartIndex] = items[event.cartIndex].copyWith(
    quantity: items[event.cartIndex].quantity + event.step,
  );
  emit(state.copyWith(orders: _updatedOrders(items)));
}

void _onItemAtIndexDecremented(
  CartItemAtIndexDecremented event,
  Emitter<CartState> emit,
) {
  final items = List<CartItem>.of(state.items);
  if (event.cartIndex < 0 || event.cartIndex >= items.length) return;
  final newQty = (items[event.cartIndex].quantity - event.step).clamp(0, 9999);
  if (newQty <= 0) {
    items.removeAt(event.cartIndex);
  } else {
    items[event.cartIndex] = items[event.cartIndex].copyWith(
      quantity: newQty,
    );
  }
  emit(state.copyWith(orders: _updatedOrders(items)));
}
```

- [ ] **Step 4: Update checkout conversion (_onPaymentConfirmed)**

Replace the `lineItems` conversion in `_onPaymentConfirmed`:

```dart
final lineItems = <InvoiceLineItem>[];
for (final item in state.items) {
  final parentIndex = lineItems.length;
  // Base line item.
  lineItems.add(InvoiceLineItem(
    description: item.displayName,
    quantity: item.quantity,
    unitPrice: item.unitPrice,
    ivaType: item.ivaType,
    productId: item.product?.id,
  ));
  // Complement sub-lines.
  for (final complement in item.complements) {
    lineItems.add(InvoiceLineItem(
      description: complement.name,
      quantity: item.quantity,
      unitPrice: complement.price,
      ivaType: item.ivaType,
      parentLineIndex: parentIndex,
    ));
  }
}
```

- [ ] **Step 5: Update old productId-based handlers**

The old `_onProductDecremented`, `_onQuantitySet`, `_onProductRemoved` handlers still reference `item.product.id`. These are still used for backwards compatibility (the `addProduct` event still exists for products without complements). Update them to use `deduplicationKey`:

In `_onProductDecremented`:
```dart
final index = items.indexWhere(
  (i) => i.deduplicationKey == event.productId,
);
```

In `_onQuantitySet`:
```dart
final index = items.indexWhere(
  (i) => i.deduplicationKey == event.productId,
);
```

In `_onProductRemoved`:
```dart
final items = state.items
    .where((i) => i.deduplicationKey != event.productId)
    .toList();
```

- [ ] **Step 6: Run analysis**

Run: `melos run analyze`

Expected: No errors in cart_bloc.dart. May still have errors in cart_panel.dart and pos_page.dart (fixed in later tasks).

- [ ] **Step 7: Commit**

```bash
git add features/feature_pos/lib/src/presentation/bloc/cart_bloc.dart
git commit -m "feat(pos): update CartBloc with complement, ad-hoc, and index-based handlers"
```

---

## Task 11: Cart Bloc Tests for New Features

**Files:**
- Create: `features/feature_pos/test/presentation/bloc/cart_bloc_complements_test.dart`

- [ ] **Step 1: Write tests**

```dart
// features/feature_pos/test/presentation/bloc/cart_bloc_complements_test.dart
import 'package:bloc_test/bloc_test.dart';
import 'package:feature_pos/src/domain/entities/cart_item.dart';
import 'package:feature_pos/src/presentation/bloc/cart_bloc.dart';
import 'package:feature_pos/src/presentation/bloc/cart_event.dart';
import 'package:feature_pos/src/presentation/bloc/cart_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

class MockProcessSaleUseCase extends Mock implements ProcessSaleUseCase {}

void main() {
  late MockProcessSaleUseCase mockProcessSale;

  final product = Product(
    id: 'p1',
    name: 'Cafe con leche',
    ticketName: 'Cafe',
    pvp: 2.00,
    ivaType: IvaType.reducido,
    categoryId: 'cat1',
  );

  final complement = Complement(
    id: 'comp1',
    name: 'Leche de avena',
    ticketName: 'Avena',
    price: 0.30,
    categoryId: 'cat1',
    sortOrder: 0,
  );

  final complement2 = Complement(
    id: 'comp2',
    name: 'Shot extra',
    ticketName: 'Shot',
    price: 0.40,
    categoryId: 'cat1',
    sortOrder: 1,
  );

  setUp(() {
    mockProcessSale = MockProcessSaleUseCase();
  });

  CartBloc buildBloc() =>
      CartBloc(processSaleUseCase: mockProcessSale);

  group('addProductWithComplements', () {
    blocTest<CartBloc, CartState>(
      'adds product with complements as new group',
      build: buildBloc,
      act: (bloc) => bloc.add(CartProductWithComplementsAdded(
        product: product,
        complements: [complement],
      )),
      verify: (bloc) {
        final items = bloc.state.items;
        expect(items.length, 1);
        expect(items[0].product, product);
        expect(items[0].complements, [complement]);
        expect(items[0].quantity, 1);
      },
    );

    blocTest<CartBloc, CartState>(
      'always creates new group even if same product exists',
      build: buildBloc,
      seed: () => CartState(orders: {
        1: [CartItem(product: product, quantity: 2)]
      }),
      act: (bloc) => bloc.add(CartProductWithComplementsAdded(
        product: product,
        complements: [complement2],
      )),
      verify: (bloc) {
        final items = bloc.state.items;
        expect(items.length, 2);
        expect(items[0].quantity, 2);
        expect(items[0].complements, isEmpty);
        expect(items[1].quantity, 1);
        expect(items[1].complements, [complement2]);
      },
    );
  });

  group('addAdHocItem', () {
    blocTest<CartBloc, CartState>(
      'adds ad-hoc item with name, price, and IVA type',
      build: buildBloc,
      act: (bloc) => bloc.add(const CartAdHocItemAdded(
        name: 'Arreglo especial',
        price: 8.00,
        ivaType: IvaType.general,
      )),
      verify: (bloc) {
        final items = bloc.state.items;
        expect(items.length, 1);
        expect(items[0].isAdHoc, isTrue);
        expect(items[0].displayName, 'Arreglo especial');
        expect(items[0].unitPrice, 8.00);
        expect(items[0].ivaType, IvaType.general);
      },
    );
  });

  group('removeComplement', () {
    blocTest<CartBloc, CartState>(
      'removes a specific complement from a cart item',
      build: buildBloc,
      seed: () => CartState(orders: {
        1: [
          CartItem(
            product: product,
            quantity: 1,
            complements: [complement, complement2],
          ),
        ]
      }),
      act: (bloc) => bloc.add(const CartComplementRemoved(
        cartIndex: 0,
        complementId: 'comp1',
      )),
      verify: (bloc) {
        final items = bloc.state.items;
        expect(items[0].complements.length, 1);
        expect(items[0].complements[0].id, 'comp2');
      },
    );
  });

  group('incrementItemAtIndex', () {
    blocTest<CartBloc, CartState>(
      'increments whole group including complements',
      build: buildBloc,
      seed: () => CartState(orders: {
        1: [
          CartItem(
            product: product,
            quantity: 1,
            complements: [complement],
          ),
        ]
      }),
      act: (bloc) => bloc.add(const CartItemAtIndexIncremented(
        cartIndex: 0,
        step: 9,
      )),
      verify: (bloc) {
        final items = bloc.state.items;
        expect(items[0].quantity, 10);
        expect(items[0].complements, [complement]);
      },
    );
  });

  group('CartItem computed properties', () {
    test('lineTotal includes complements', () {
      final item = CartItem(
        product: product,
        quantity: 2,
        complements: [complement, complement2],
      );
      // (2.00 + 0.30 + 0.40) * 2 = 5.40
      expect(item.lineTotal, closeTo(5.40, 0.001));
    });

    test('ad-hoc item computes correctly', () {
      final item = CartItem(
        adHocName: 'Custom',
        adHocPrice: 10.00,
        adHocIvaType: IvaType.general,
        quantity: 3,
      );
      expect(item.lineTotal, closeTo(30.00, 0.001));
      expect(item.isAdHoc, isTrue);
    });

    test('priceOverride replaces product pvp', () {
      final item = CartItem(
        product: product,
        priceOverride: 1.50,
        quantity: 1,
      );
      expect(item.unitPrice, 1.50);
      expect(item.hasPriceOverride, isTrue);
    });

    test('deduplicationKey is null when complements present', () {
      final item = CartItem(
        product: product,
        quantity: 1,
        complements: [complement],
      );
      expect(item.deduplicationKey, isNull);
    });

    test('deduplicationKey is productId when no complements', () {
      final item = CartItem(
        product: product,
        quantity: 1,
      );
      expect(item.deduplicationKey, 'p1');
    });
  });
}
```

- [ ] **Step 2: Run tests**

Run: `cd /Users/sebastiancardona/Verifactu/mollar_tpv/features/feature_pos && dart test test/presentation/bloc/cart_bloc_complements_test.dart -v`

Expected: All tests PASS.

- [ ] **Step 3: Commit**

```bash
git add features/feature_pos/test/presentation/bloc/cart_bloc_complements_test.dart
git commit -m "test(pos): add CartBloc tests for complements, ad-hoc items, and price overrides"
```

---

## Task 12: Complement Selection Bottom Sheet

**Files:**
- Create: `features/feature_pos/lib/src/presentation/widgets/complement_selection_sheet.dart`

- [ ] **Step 1: Create the complement selection sheet**

```dart
// features/feature_pos/lib/src/presentation/widgets/complement_selection_sheet.dart
import 'package:flutter/material.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Bottom sheet for selecting complements when adding a product to the cart.
///
/// Returns the selected [List<Complement>] on "Anadir", or null on dismiss /
/// "Sin extras".
class ComplementSelectionSheet extends StatefulWidget {
  const ComplementSelectionSheet({
    required this.product,
    required this.complements,
    super.key,
  });

  final Product product;
  final List<Complement> complements;

  /// Shows the sheet and returns selected complements, or null if dismissed.
  static Future<List<Complement>?> show({
    required BuildContext context,
    required Product product,
    required List<Complement> complements,
  }) {
    return showModalBottomSheet<List<Complement>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ComplementSelectionSheet(
        product: product,
        complements: complements,
      ),
    );
  }

  @override
  State<ComplementSelectionSheet> createState() =>
      _ComplementSelectionSheetState();
}

class _ComplementSelectionSheetState extends State<ComplementSelectionSheet> {
  final _selected = <String>{};

  double get _extrasTotal => widget.complements
      .where((c) => _selected.contains(c.id))
      .fold<double>(0, (sum, c) => sum + c.price);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Text(
              widget.product.name,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${context.l10n.posComplementsBasePrice}: '
              '€${widget.product.pvp.toStringAsFixed(2)}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),

            // Complement list
            ...widget.complements.map((complement) {
              final isSelected = _selected.contains(complement.id);
              return CheckboxListTile(
                value: isSelected,
                onChanged: (_) {
                  setState(() {
                    if (isSelected) {
                      _selected.remove(complement.id);
                    } else {
                      _selected.add(complement.id);
                    }
                  });
                },
                title: Text(complement.name),
                subtitle: Text('+€${complement.price.toStringAsFixed(2)}'),
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
              );
            }),

            const SizedBox(height: 16),

            // Extras total
            if (_selected.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${context.l10n.posComplementsExtrasTotal}: '
                  '+€${_extrasTotal.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(<Complement>[]),
                    child: Text(context.l10n.posComplementsNoExtras),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      final selected = widget.complements
                          .where((c) => _selected.contains(c.id))
                          .toList();
                      Navigator.of(context).pop(selected);
                    },
                    child: Text(context.l10n.posComplementsAdd),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Add l10n keys**

Add the following keys to the Spanish, English, and Catalan ARB files (or CSV if that's the pattern):

| Key | ES | EN | CA |
|-----|----|----|-----|
| `posComplementsBasePrice` | Precio base | Base price | Preu base |
| `posComplementsExtrasTotal` | Total extras | Extras total | Total extres |
| `posComplementsNoExtras` | Sin extras | No extras | Sense extres |
| `posComplementsAdd` | Anadir | Add | Afegir |

- [ ] **Step 3: Run analysis**

Run: `melos run analyze`

Expected: No errors.

- [ ] **Step 4: Commit**

```bash
git add features/feature_pos/lib/src/presentation/widgets/complement_selection_sheet.dart
git commit -m "feat(pos): add ComplementSelectionSheet bottom sheet widget"
```

---

## Task 13: Ad-Hoc Item Bottom Sheet

**Files:**
- Create: `features/feature_pos/lib/src/presentation/widgets/adhoc_item_sheet.dart`

- [ ] **Step 1: Create the ad-hoc item sheet**

```dart
// features/feature_pos/lib/src/presentation/widgets/adhoc_item_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_l10n/mollar_l10n.dart';

/// Result from the ad-hoc item entry sheet.
class AdHocItemResult {
  const AdHocItemResult({
    required this.name,
    required this.price,
    required this.ivaType,
  });

  final String name;
  final double price;
  final IvaType ivaType;
}

/// Bottom sheet for entering an ad-hoc (free-form) item.
class AdHocItemSheet extends StatefulWidget {
  const AdHocItemSheet({super.key});

  static Future<AdHocItemResult?> show(BuildContext context) {
    return showModalBottomSheet<AdHocItemResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const AdHocItemSheet(),
    );
  }

  @override
  State<AdHocItemSheet> createState() => _AdHocItemSheetState();
}

class _AdHocItemSheetState extends State<AdHocItemSheet> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  IvaType _selectedIva = IvaType.general;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final priceText = _priceController.text.replaceAll(',', '.');
    final price = double.tryParse(priceText);

    if (name.isEmpty || price == null || price <= 0) return;

    Navigator.of(context).pop(AdHocItemResult(
      name: name,
      price: price,
      ivaType: _selectedIva,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.posAdHocTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: context.l10n.posAdHocName,
                border: const OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceController,
              decoration: InputDecoration(
                labelText: context.l10n.posAdHocPrice,
                prefixText: '€ ',
                border: const OutlineInputBorder(),
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<IvaType>(
              value: _selectedIva,
              decoration: InputDecoration(
                labelText: context.l10n.posAdHocIvaType,
                border: const OutlineInputBorder(),
              ),
              items: IvaType.values.map((type) {
                final label = switch (type) {
                  IvaType.general => '${context.l10n.ivaGeneral21} (21%)',
                  IvaType.reducido => '${context.l10n.ivaReducido10} (10%)',
                  IvaType.superreducido =>
                    '${context.l10n.ivaSuperreducido4} (4%)',
                  IvaType.exento => context.l10n.ivaExento,
                };
                return DropdownMenuItem(value: type, child: Text(label));
              }).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedIva = v);
              },
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submit,
              child: Text(context.l10n.posComplementsAdd),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Add l10n keys**

| Key | ES | EN | CA |
|-----|----|----|-----|
| `posAdHocTitle` | Producto libre | Custom item | Producte lliure |
| `posAdHocName` | Nombre | Name | Nom |
| `posAdHocPrice` | Precio (PVP) | Price (PVP) | Preu (PVP) |
| `posAdHocIvaType` | Tipo de IVA | IVA type | Tipus d'IVA |

- [ ] **Step 3: Run analysis**

Run: `melos run analyze`

Expected: No errors.

- [ ] **Step 4: Commit**

```bash
git add features/feature_pos/lib/src/presentation/widgets/adhoc_item_sheet.dart
git commit -m "feat(pos): add AdHocItemSheet bottom sheet for free-form items"
```

---

## Task 14: Update CartPanel for Complement Sub-Lines + Ad-Hoc Marker

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/widgets/cart_panel.dart`

- [ ] **Step 1: Update the ListView.builder in CartPanel**

Replace the `itemBuilder` in the `ListView.separated` (lines ~142-172) to use index-based events and render complement sub-lines:

```dart
itemBuilder: (context, index) {
  final item = state.items[index];
  return _CartItemGroup(
    item: item,
    cartIndex: index,
  );
},
```

- [ ] **Step 2: Replace _CartItemRow with _CartItemGroup**

Replace the `_CartItemRow` widget with a new `_CartItemGroup` that renders the parent row + complement sub-lines:

```dart
class _CartItemGroup extends StatelessWidget {
  const _CartItemGroup({
    required this.item,
    required this.cartIndex,
  });

  final CartItem item;
  final int cartIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Parent row
          Row(
            children: [
              // Ad-hoc marker
              if (item.isAdHoc)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.star,
                    size: 14,
                    color: theme.colorScheme.tertiary,
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayName,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _priceLabel(item),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              QuantityStepper(
                quantity: item.quantity,
                onIncrement: (step) =>
                    context.read<CartBloc>().add(
                      CartItemAtIndexIncremented(
                        cartIndex: cartIndex,
                        step: step,
                      ),
                    ),
                onDecrement: (step) =>
                    context.read<CartBloc>().add(
                      CartItemAtIndexDecremented(
                        cartIndex: cartIndex,
                        step: step,
                      ),
                    ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () =>
                    context.read<CartBloc>().add(
                      CartItemAtIndexRemoved(cartIndex: cartIndex),
                    ),
                iconSize: 18,
                visualDensity: VisualDensity.compact,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
          // Complement sub-lines
          for (final complement in item.complements)
            Padding(
              padding: const EdgeInsets.only(left: 24, top: 2),
              child: Row(
                children: [
                  Icon(
                    Icons.subdirectory_arrow_right,
                    size: 14,
                    color: theme.colorScheme.outline,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${complement.name}  '
                      '+€${complement.price.toStringAsFixed(2)}'
                      ' ×${item.quantity}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  // Remove individual complement
                  InkWell(
                    onTap: () => context.read<CartBloc>().add(
                      CartComplementRemoved(
                        cartIndex: cartIndex,
                        complementId: complement.id,
                      ),
                    ),
                    child: Icon(
                      Icons.close,
                      size: 14,
                      color: theme.colorScheme.outline,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  String _priceLabel(CartItem item) {
    if (item.hasPriceOverride) {
      return '€${item.unitPrice.toStringAsFixed(2)} × ${item.quantity}'
          ' = €${item.lineTotal.toStringAsFixed(2)}';
    }
    if (item.complements.isEmpty) {
      return '€${item.unitPrice.toStringAsFixed(2)} × ${item.quantity}'
          ' = €${item.lineTotal.toStringAsFixed(2)}';
    }
    return '€${item.unitPriceWithComplements.toStringAsFixed(2)} × ${item.quantity}'
        ' = €${item.lineTotal.toStringAsFixed(2)}';
  }
}
```

- [ ] **Step 3: Update imports**

Add to the imports of `cart_panel.dart`:

```dart
import 'package:feature_pos/src/domain/entities/cart_item.dart';
```

- [ ] **Step 4: Run analysis**

Run: `melos run analyze`

Expected: No errors.

- [ ] **Step 5: Commit**

```bash
git add features/feature_pos/lib/src/presentation/widgets/cart_panel.dart
git commit -m "feat(pos): update CartPanel with complement sub-lines and ad-hoc markers"
```

---

## Task 15: Wire Complements into POS Page + Product Grid

**Files:**
- Modify: `features/feature_pos/lib/src/presentation/pages/pos_page.dart`
- Modify: `features/feature_pos/lib/src/presentation/widgets/product_grid.dart`

- [ ] **Step 1: Add complement data to POS page state**

In `_PosPageState`, add a field to hold complements per category:

```dart
Map<String, List<Complement>> _complementsByCategory = {};
```

Add a method to load complements when category changes. Import `GetComplementsUseCase` and add to `_onCategorySelected`:

Since `feature_pos` already imports `feature_catalog` (documented tech debt), we can access `GetComplementsUseCase` from GetIt. However, the cleaner approach is to pass complements from the catalog BLoC or load via GetIt directly.

Add to `_PosPageState`:

```dart
Future<void> _loadComplements(String categoryId) async {
  final useCase = GetIt.instance<GetComplementsUseCase>();
  final result = await useCase(GetComplementsParams(categoryId: categoryId));
  result.fold(
    (_) {},
    (complements) {
      if (mounted) {
        setState(() {
          _complementsByCategory[categoryId] = complements;
        });
      }
    },
  );
}
```

Import at top:

```dart
import 'package:feature_catalog/src/domain/usecases/get_complements_use_case.dart';
import 'package:get_it/get_it.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
```

Note: `mollar_catalog_domain` is already imported. Add the others.

- [ ] **Step 2: Update onProductTap to check for complements**

Replace the `onProductTap` callback in `_buildProductGrid()`:

```dart
onProductTap: (product) async {
  final categoryId = product.categoryId;
  if (categoryId != null) {
    // Ensure complements are loaded for this category.
    if (!_complementsByCategory.containsKey(categoryId)) {
      await _loadComplements(categoryId);
    }
    final complements = _complementsByCategory[categoryId] ?? [];
    if (complements.isNotEmpty && context.mounted) {
      final selected = await ComplementSelectionSheet.show(
        context: context,
        product: product,
        complements: complements,
      );
      if (!context.mounted) return;
      if (selected == null) return; // dismissed

      if (selected.isEmpty) {
        // "Sin extras" — add bare product (but as new group since category has complements)
        context.read<CartBloc>().add(
          CartProductWithComplementsAdded(
            product: product,
            complements: const [],
          ),
        );
      } else {
        context.read<CartBloc>().add(
          CartProductWithComplementsAdded(
            product: product,
            complements: selected,
          ),
        );
      }
      return;
    }
  }
  // No complements — normal add (deduplicate/increment).
  if (context.mounted) {
    context.read<CartBloc>().add(CartProductAdded(product: product));
  }
},
```

Import the complement sheet:

```dart
import 'package:feature_pos/src/presentation/widgets/complement_selection_sheet.dart';
```

- [ ] **Step 3: Add "Producto libre" button to the product grid area**

In `_buildProductGrid`, add the ad-hoc button. Wrap the `ProductGrid` and add an ad-hoc card. The simplest approach: add a special card to the `ProductGrid` widget, or add a button above/below the grid.

Better approach — add a persistent "Producto libre" button in the POS page, above the product grid or as part of the layout. In wide layout, add it at the top of the product area column:

In `_buildProductGrid`, wrap the `ProductGrid` in a `Column` and add an ad-hoc button row:

```dart
return Column(
  children: [
    if (showBack &&
        _selectedCategoryId != CategoryChipBar.all &&
        _selectedCategoryId != CategorySideRail.all &&
        _selectedCategoryId != CategoryChipBar.uncategorized &&
        _selectedCategoryId != CategorySideRail.uncategorized)
      _BackToCategories(
        onTap: () => _onCategorySelected(null),
      ),
    // Ad-hoc item button row
    Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () => _addAdHocItem(context),
          icon: const Icon(Icons.edit_note),
          label: Text(context.l10n.posAdHocTitle),
          style: OutlinedButton.styleFrom(
            side: BorderSide(
              color: theme.colorScheme.outline,
              style: BorderStyle.solid,
            ),
          ),
        ),
      ),
    ),
    Expanded(
      child: ProductGrid(
        products: products,
        categories: categories,
        onProductTap: (product) async { /* as above */ },
      ),
    ),
  ],
);
```

Add the `_addAdHocItem` method to `_PosPageState`:

```dart
Future<void> _addAdHocItem(BuildContext context) async {
  final result = await AdHocItemSheet.show(context);
  if (result != null && context.mounted) {
    context.read<CartBloc>().add(CartAdHocItemAdded(
      name: result.name,
      price: result.price,
      ivaType: result.ivaType,
    ));
  }
}
```

Import:

```dart
import 'package:feature_pos/src/presentation/widgets/adhoc_item_sheet.dart';
```

- [ ] **Step 4: Run analysis**

Run: `melos run analyze`

Expected: No errors.

- [ ] **Step 5: Run all tests**

Run: `melos run test`

Expected: All tests pass.

- [ ] **Step 6: Commit**

```bash
git add features/feature_pos/lib/src/presentation/pages/pos_page.dart \
       features/feature_pos/lib/src/presentation/widgets/product_grid.dart
git commit -m "feat(pos): wire complement selection and ad-hoc item entry into POS flow"
```

---

## Task 16: Complements Subsection in Category Form (Catalog Page)

**Files:**
- Modify: `features/feature_catalog/lib/src/presentation/pages/catalog_page.dart`

- [ ] **Step 1: Add complements management to _CategoryFormDialog**

This is a UI-heavy task. In the existing `_CategoryFormDialog` in `catalog_page.dart`, add a complements list section below the color picker. This section:

- Loads existing complements for the category (in edit mode).
- Shows a list of complements with name, ticket name, price, and delete button.
- Has an "Add complement" button that adds an inline row.
- Each complement row is editable.
- On save, creates/updates/deletes complements as needed.

Since this dialog already manages category CRUD, extend it to also manage complements. The dialog needs access to `GetComplementsUseCase`, `CreateComplementUseCase`, `UpdateComplementUseCase`, `DeleteComplementUseCase` from GetIt.

This is a large UI change. The key integration points:

1. In the `_CategoryFormDialog` `initState`, if editing, load complements via `GetComplementsUseCase`.
2. Maintain a local `List<_ComplementFormData>` for the form state.
3. On save, diff the local list against the original to create/update/delete.

The detailed implementation should follow the existing form dialog patterns in the file (TextField, validation, save button).

- [ ] **Step 2: Run analysis**

Run: `melos run analyze`

Expected: No errors.

- [ ] **Step 3: Commit**

```bash
git add features/feature_catalog/lib/src/presentation/pages/catalog_page.dart
git commit -m "feat(catalog): add complements CRUD subsection to category form dialog"
```

---

## Task 17: Update Invoice Repository Mapping

**Files:**
- Modify: `features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart`

- [ ] **Step 1: Update LineItemRecord → InvoiceLineItem mapping**

Find the method in `InvoiceRepositoryImpl` that maps `LineItemRecord` to `InvoiceLineItem` and add:

```dart
parentLineIndex: record.parentLineIndex,
```

- [ ] **Step 2: Run analysis and tests**

Run: `melos run analyze && melos run test`

Expected: All pass.

- [ ] **Step 3: Commit**

```bash
git add features/feature_invoice/lib/src/data/repositories/invoice_repository_impl.dart
git commit -m "feat(invoice): map parentLineIndex in InvoiceRepositoryImpl"
```

---

## Task 18: Final Integration + Full Test Run

**Files:**
- Modify: `features/feature_pos/lib/feature_pos.dart` (export new widgets)

- [ ] **Step 1: Update barrel exports**

In `features/feature_pos/lib/feature_pos.dart`, add:

```dart
export 'src/presentation/widgets/complement_selection_sheet.dart';
export 'src/presentation/widgets/adhoc_item_sheet.dart';
```

- [ ] **Step 2: Run full analysis**

Run: `melos run analyze`

Expected: 0 errors, 0 warnings.

- [ ] **Step 3: Run full test suite**

Run: `melos run test`

Expected: All tests pass (existing + new complement/ad-hoc tests).

- [ ] **Step 4: Commit**

```bash
git add features/feature_pos/lib/feature_pos.dart
git commit -m "feat(pos): export complement and ad-hoc sheet widgets from barrel"
```

- [ ] **Step 5: Run the app to verify**

Run: `cd /Users/sebastiancardona/Verifactu/mollar_tpv/app && flutter run`

Manual verification:
1. Go to Catalog → edit a category → add complements → save
2. Go to POS → tap a product from that category → complement sheet appears
3. Select complements → confirm → cart shows parent + indented sub-lines
4. Press + on cart row → quantity increments for whole group
5. Tap "Producto libre" → fill form → ad-hoc item appears with ★ marker
6. Complete a checkout → invoice shows complement lines with parentLineIndex
