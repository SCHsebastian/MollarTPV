# Dev Seed — Mock Pre-Population Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a dev-only seed screen that pre-populates the database from JSON templates or custom JSON files on first launch.

**Architecture:** New `/dev-seed` route in `app/` with `SeedParser` (pure JSON→entities), `SeedService` (orchestrates via repositories), and `DevSeedBloc` (UI state). Bundled JSON templates stored as asset files. Router redirects to `/dev-seed` instead of `/settings/business` in dev mode when unconfigured.

**Tech Stack:** Flutter, flutter_bloc, go_router, get_it, fpdart

**Spec:** `docs/superpowers/specs/2026-03-25-dev-seed-mock-prepopulation-design.md`

---

### Task 1: SeedData Model

**Files:**
- Create: `app/lib/src/dev/seed_data.dart`

- [ ] **Step 1: Create SeedData class**

Plain immutable Dart class (no Freezed — avoids adding build_runner to `app/`):

```dart
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';

class SeedData {
  const SeedData({
    required this.templateName,
    required this.businessConfig,
    this.categories = const [],
    this.products = const [],
    this.clients = const [],
  });

  final String templateName;
  final BusinessConfig businessConfig;
  final List<Category> categories;
  final List<Product> products;
  final List<Client> clients;
}
```

- [ ] **Step 2: Commit**

```bash
git add app/lib/src/dev/seed_data.dart
git commit -m "feat(dev-seed): add SeedData model"
```

---

### Task 2: SeedParser — Tests First

**Files:**
- Create: `app/test/src/dev/seed_parser_test.dart`
- Create: `app/lib/src/dev/seed_parser.dart`

- [ ] **Step 1: Write failing tests for SeedParser**

```dart
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_tpv/src/dev/seed_parser.dart';

void main() {
  group('SeedParser', () {
    test('parses valid JSON with all sections', () {
      final json = jsonEncode({
        'templateName': 'Test Template',
        'businessConfig': {
          'nif': '12345678Z',
          'nombreRazon': 'Test S.L.',
          'street': 'Calle Test 1',
          'postalCode': '07001',
          'city': 'Palma',
          'province': 'Illes Balears',
          'invoiceSeriesPrefix': 'AF2',
          'installationNumber': 'DEV-001',
          'softwareId': 'MOLLAR-DEV',
          'softwareVersion': '0.1.0',
        },
        'categories': [
          {'id': 'cat-1', 'name': 'Cortes', 'color': 4290145660},
        ],
        'products': [
          {
            'id': 'prod-1',
            'name': 'Corte caballero',
            'ticketName': 'Corte cab.',
            'pvp': 15.0,
            'ivaType': 'general',
            'categoryId': 'cat-1',
          },
        ],
        'clients': [
          {
            'id': 'cli-1',
            'nif': '12345678Z',
            'name': 'Cliente Demo',
          },
        ],
      });

      final result = SeedParser.parse(json);

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Should succeed'),
        (data) {
          expect(data.templateName, 'Test Template');
          expect(data.businessConfig.nombreRazon, 'Test S.L.');
          expect(data.categories.length, 1);
          expect(data.products.length, 1);
          expect(data.clients.length, 1);
        },
      );
    });

    test('parses valid JSON with only businessConfig', () {
      final json = jsonEncode({
        'templateName': 'Minimal',
        'businessConfig': {
          'nif': '12345678Z',
          'nombreRazon': 'Test S.L.',
          'street': 'Calle Test 1',
          'postalCode': '07001',
          'city': 'Palma',
          'province': 'Illes Balears',
          'invoiceSeriesPrefix': 'AF2',
          'installationNumber': 'DEV-001',
          'softwareId': 'MOLLAR-DEV',
          'softwareVersion': '0.1.0',
        },
      });

      final result = SeedParser.parse(json);

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Should succeed'),
        (data) {
          expect(data.categories, isEmpty);
          expect(data.products, isEmpty);
          expect(data.clients, isEmpty);
        },
      );
    });

    test('returns Failure for invalid JSON string', () {
      final result = SeedParser.parse('not json');

      expect(result.isLeft(), isTrue);
    });

    test('returns Failure for missing businessConfig', () {
      final json = jsonEncode({
        'templateName': 'No Config',
      });

      final result = SeedParser.parse(json);

      expect(result.isLeft(), isTrue);
    });

    test('returns Failure for invalid NIF in businessConfig', () {
      final json = jsonEncode({
        'templateName': 'Bad NIF',
        'businessConfig': {
          'nif': 'INVALIDNIF',
          'nombreRazon': 'Test S.L.',
          'street': 'Calle Test 1',
          'postalCode': '07001',
          'city': 'Palma',
          'province': 'Illes Balears',
          'invoiceSeriesPrefix': 'AF2',
          'installationNumber': 'DEV-001',
          'softwareId': 'MOLLAR-DEV',
          'softwareVersion': '0.1.0',
        },
      });

      final result = SeedParser.parse(json);

      expect(result.isLeft(), isTrue);
    });

    test('returns Failure for invalid ivaType in product', () {
      final json = jsonEncode({
        'templateName': 'Bad IVA',
        'businessConfig': {
          'nif': '12345678Z',
          'nombreRazon': 'Test S.L.',
          'street': 'Calle Test 1',
          'postalCode': '07001',
          'city': 'Palma',
          'province': 'Illes Balears',
          'invoiceSeriesPrefix': 'AF2',
          'installationNumber': 'DEV-001',
          'softwareId': 'MOLLAR-DEV',
          'softwareVersion': '0.1.0',
        },
        'products': [
          {
            'id': 'p1',
            'name': 'Bad',
            'ticketName': 'Bad',
            'pvp': 10.0,
            'ivaType': 'nonexistent',
          },
        ],
      });

      final result = SeedParser.parse(json);

      expect(result.isLeft(), isTrue);
    });

    test('applies defaults for optional BusinessConfig fields', () {
      final json = jsonEncode({
        'templateName': 'Defaults',
        'businessConfig': {
          'nif': '12345678Z',
          'nombreRazon': 'Test S.L.',
          'street': 'Calle Test 1',
          'postalCode': '07001',
          'city': 'Palma',
          'province': 'Illes Balears',
          'invoiceSeriesPrefix': 'AF2',
          'installationNumber': 'DEV-001',
          'softwareId': 'MOLLAR-DEV',
          'softwareVersion': '0.1.0',
        },
      });

      final result = SeedParser.parse(json);

      result.fold(
        (_) => fail('Should succeed'),
        (data) {
          expect(data.businessConfig.countryCode, 'ES');
          expect(data.businessConfig.softwareName, 'Mollar TPV');
          expect(data.businessConfig.nombreComercial, isNull);
        },
      );
    });
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd app && flutter test test/src/dev/seed_parser_test.dart`
Expected: Compilation error — `SeedParser` doesn't exist yet.

- [ ] **Step 3: Implement SeedParser**

```dart
import 'dart:convert';

import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

import 'seed_data.dart';

abstract final class SeedParser {
  /// Parses a JSON string into [SeedData].
  ///
  /// Returns [Left] with a [Failure] if the JSON is invalid,
  /// required fields are missing, or NIF/IVA validation fails.
  static Either<Failure, SeedData> parse(String jsonString) {
    try {
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      final templateName = map['templateName'] as String? ?? 'Unnamed';

      // --- BusinessConfig (required) ---
      final bcMap = map['businessConfig'] as Map<String, dynamic>?;
      if (bcMap == null) {
        return const Left(
          CacheFailure('Missing required field: businessConfig'),
        );
      }

      final nifResult = SpanishTaxId.parse(bcMap['nif'] as String? ?? '');
      final SpanishTaxId nif;
      switch (nifResult) {
        case Left(value: final failure):
          return Left(CacheFailure('Invalid business NIF: ${failure.message}'));
        case Right(value: final value):
          nif = value;
      }

      final businessConfig = BusinessConfig(
        nif: nif,
        nombreRazon: bcMap['nombreRazon'] as String,
        nombreComercial: bcMap['nombreComercial'] as String?,
        street: bcMap['street'] as String,
        postalCode: bcMap['postalCode'] as String,
        city: bcMap['city'] as String,
        province: bcMap['province'] as String,
        countryCode: bcMap['countryCode'] as String? ?? 'ES',
        invoiceSeriesPrefix: bcMap['invoiceSeriesPrefix'] as String,
        installationNumber: bcMap['installationNumber'] as String,
        softwareId: bcMap['softwareId'] as String,
        softwareVersion: bcMap['softwareVersion'] as String,
        softwareName: bcMap['softwareName'] as String? ?? 'Mollar TPV',
      );

      // --- Categories (optional) ---
      final categories = <Category>[];
      final catList = map['categories'] as List<dynamic>? ?? [];
      for (final catMap in catList.cast<Map<String, dynamic>>()) {
        categories.add(
          Category(
            id: catMap['id'] as String,
            name: catMap['name'] as String,
            color: catMap['color'] as int,
          ),
        );
      }

      // --- Products (optional) ---
      final products = <Product>[];
      final prodList = map['products'] as List<dynamic>? ?? [];
      for (final prodMap in prodList.cast<Map<String, dynamic>>()) {
        final ivaName = prodMap['ivaType'] as String;
        final ivaType = IvaType.values.where((e) => e.name == ivaName);
        if (ivaType.isEmpty) {
          return Left(
            CacheFailure('Invalid ivaType "$ivaName" in product ${prodMap['id']}'),
          );
        }
        products.add(
          Product(
            id: prodMap['id'] as String,
            name: prodMap['name'] as String,
            ticketName: prodMap['ticketName'] as String,
            pvp: (prodMap['pvp'] as num).toDouble(),
            ivaType: ivaType.first,
            categoryId: prodMap['categoryId'] as String?,
          ),
        );
      }

      // --- Clients (optional) ---
      final clients = <Client>[];
      final clientList = map['clients'] as List<dynamic>? ?? [];
      for (final cliMap in clientList.cast<Map<String, dynamic>>()) {
        final cliNifResult =
            SpanishTaxId.parse(cliMap['nif'] as String? ?? '');
        final SpanishTaxId cliNif;
        switch (cliNifResult) {
          case Left(value: final failure):
            return Left(
              CacheFailure(
                'Invalid client NIF for ${cliMap['name']}: ${failure.message}',
              ),
            );
          case Right(value: final value):
            cliNif = value;
        }

        clients.add(
          Client(
            id: cliMap['id'] as String,
            nif: cliNif,
            name: cliMap['name'] as String,
            street: cliMap['street'] as String?,
            postalCode: cliMap['postalCode'] as String?,
            city: cliMap['city'] as String?,
            province: cliMap['province'] as String?,
          ),
        );
      }

      return Right(
        SeedData(
          templateName: templateName,
          businessConfig: businessConfig,
          categories: categories,
          products: products,
          clients: clients,
        ),
      );
    } on FormatException {
      return const Left(CacheFailure('Invalid JSON format'));
    } on TypeError catch (e) {
      return Left(CacheFailure('JSON type error: $e'));
    } on Exception catch (e) {
      return Left(CacheFailure('Failed to parse seed data: $e'));
    }
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd app && flutter test test/src/dev/seed_parser_test.dart -v`
Expected: All 7 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/src/dev/seed_parser.dart app/test/src/dev/seed_parser_test.dart
git commit -m "feat(dev-seed): add SeedParser with tests"
```

---

### Task 3: SeedService — Tests First

**Files:**
- Create: `app/test/src/dev/seed_service_test.dart`
- Create: `app/lib/src/dev/seed_service.dart`

- [ ] **Step 1: Write failing tests for SeedService**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_tpv/src/dev/seed_data.dart';
import 'package:mollar_tpv/src/dev/seed_service.dart';

class MockBusinessConfigRepository extends Mock
    implements BusinessConfigRepository {}

class MockCategoryRepository extends Mock implements CategoryRepository {}

class MockProductRepository extends Mock implements ProductRepository {}

class MockClientRepository extends Mock implements ClientRepository {}

// Fake classes for mocktail fallback registration
class FakeBusinessConfig extends Fake implements BusinessConfig {}
class FakeCategory extends Fake implements Category {}
class FakeProduct extends Fake implements Product {}
class FakeClient extends Fake implements Client {}

void main() {
  late SeedService service;
  late MockBusinessConfigRepository businessRepo;
  late MockCategoryRepository categoryRepo;
  late MockProductRepository productRepo;
  late MockClientRepository clientRepo;

  final testNif = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());

  final testConfig = BusinessConfig(
    nif: testNif,
    nombreRazon: 'Test S.L.',
    street: 'Calle Test 1',
    postalCode: '07001',
    city: 'Palma',
    province: 'Illes Balears',
    invoiceSeriesPrefix: 'AF2',
    installationNumber: 'DEV-001',
    softwareId: 'MOLLAR-DEV',
    softwareVersion: '0.1.0',
  );

  final testCategory = Category(id: 'cat-1', name: 'Test', color: 0xFF000000);
  final testProduct = Product(
    id: 'prod-1',
    name: 'Test Product',
    ticketName: 'Test',
    pvp: 10.0,
    ivaType: IvaType.general,
    categoryId: 'cat-1',
  );
  final testClient = Client(id: 'cli-1', nif: testNif, name: 'Test Client');

  setUpAll(() {
    registerFallbackValue(FakeBusinessConfig());
    registerFallbackValue(FakeCategory());
    registerFallbackValue(FakeProduct());
    registerFallbackValue(FakeClient());
  });

  setUp(() {
    businessRepo = MockBusinessConfigRepository();
    categoryRepo = MockCategoryRepository();
    productRepo = MockProductRepository();
    clientRepo = MockClientRepository();
    service = SeedService(
      businessConfigRepository: businessRepo,
      categoryRepository: categoryRepo,
      productRepository: productRepo,
      clientRepository: clientRepo,
    );
  });

  test('seeds all data in correct order', () async {
    when(() => businessRepo.saveConfig(any()))
        .thenAnswer((_) async => Right(testConfig));
    when(() => categoryRepo.createCategory(any()))
        .thenAnswer((_) async => Right(testCategory));
    when(() => productRepo.createProduct(any()))
        .thenAnswer((_) async => Right(testProduct));
    when(() => clientRepo.createClient(any()))
        .thenAnswer((_) async => Right(testClient));

    final seedData = SeedData(
      templateName: 'Test',
      businessConfig: testConfig,
      categories: [testCategory],
      products: [testProduct],
      clients: [testClient],
    );

    final result = await service.seed(seedData);

    expect(result.isRight(), isTrue);

    verifyInOrder([
      () => businessRepo.saveConfig(testConfig),
      () => categoryRepo.createCategory(testCategory),
      () => productRepo.createProduct(testProduct),
      () => clientRepo.createClient(testClient),
    ]);
  });

  test('returns Failure when businessConfig save fails', () async {
    when(() => businessRepo.saveConfig(any()))
        .thenAnswer((_) async => const Left(CacheFailure('DB error')));

    final seedData = SeedData(
      templateName: 'Test',
      businessConfig: testConfig,
    );

    final result = await service.seed(seedData);

    expect(result.isLeft(), isTrue);
    verifyNever(() => categoryRepo.createCategory(any()));
  });

  test('seeds with empty optional lists', () async {
    when(() => businessRepo.saveConfig(any()))
        .thenAnswer((_) async => Right(testConfig));

    final seedData = SeedData(
      templateName: 'Minimal',
      businessConfig: testConfig,
    );

    final result = await service.seed(seedData);

    expect(result.isRight(), isTrue);
    verify(() => businessRepo.saveConfig(testConfig)).called(1);
    verifyNever(() => categoryRepo.createCategory(any()));
    verifyNever(() => productRepo.createProduct(any()));
    verifyNever(() => clientRepo.createClient(any()));
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `cd app && flutter test test/src/dev/seed_service_test.dart`
Expected: Compilation error — `SeedService` doesn't exist yet.

- [ ] **Step 3: Implement SeedService**

```dart
import 'package:fpdart/fpdart.dart';
import 'package:mollar_business_domain/mollar_business_domain.dart';
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

import 'seed_data.dart';

class SeedService {
  const SeedService({
    required BusinessConfigRepository businessConfigRepository,
    required CategoryRepository categoryRepository,
    required ProductRepository productRepository,
    required ClientRepository clientRepository,
  })  : _businessConfigRepo = businessConfigRepository,
        _categoryRepo = categoryRepository,
        _productRepo = productRepository,
        _clientRepo = clientRepository;

  final BusinessConfigRepository _businessConfigRepo;
  final CategoryRepository _categoryRepo;
  final ProductRepository _productRepo;
  final ClientRepository _clientRepo;

  /// Seeds the database with [data].
  ///
  /// Inserts in order: BusinessConfig → Categories → Products → Clients.
  /// Returns [Left] on the first failure encountered.
  Future<Either<Failure, Unit>> seed(SeedData data) async {
    // 1. BusinessConfig (required, upsert)
    final configResult = await _businessConfigRepo.saveConfig(
      data.businessConfig,
    );
    if (configResult.isLeft()) {
      return Left(
        configResult.getLeft().getOrElse(
              () => const CacheFailure('Failed to save business config'),
            ),
      );
    }

    // 2. Categories
    for (final category in data.categories) {
      final result = await _categoryRepo.createCategory(category);
      if (result.isLeft()) {
        return Left(
          result.getLeft().getOrElse(
                () => CacheFailure('Failed to create category: ${category.id}'),
              ),
        );
      }
    }

    // 3. Products
    for (final product in data.products) {
      final result = await _productRepo.createProduct(product);
      if (result.isLeft()) {
        return Left(
          result.getLeft().getOrElse(
                () => CacheFailure('Failed to create product: ${product.id}'),
              ),
        );
      }
    }

    // 4. Clients
    for (final client in data.clients) {
      final result = await _clientRepo.createClient(client);
      if (result.isLeft()) {
        return Left(
          result.getLeft().getOrElse(
                () => CacheFailure('Failed to create client: ${client.id}'),
              ),
        );
      }
    }

    return const Right(unit);
  }
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `cd app && flutter test test/src/dev/seed_service_test.dart -v`
Expected: All 3 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add app/lib/src/dev/seed_service.dart app/test/src/dev/seed_service_test.dart
git commit -m "feat(dev-seed): add SeedService with tests"
```

---

### Task 4: DevSeedBloc

**Files:**
- Create: `app/lib/src/dev/dev_seed_bloc.dart`

- [ ] **Step 1: Create DevSeedBloc with events and states**

```dart
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import 'seed_parser.dart';
import 'seed_service.dart';

// --- Events ---

sealed class DevSeedEvent {
  const DevSeedEvent();
}

final class TemplateSeedRequested extends DevSeedEvent {
  const TemplateSeedRequested(this.assetPath);
  final String assetPath;
}

final class JsonStringSeedRequested extends DevSeedEvent {
  const JsonStringSeedRequested(this.jsonString);
  final String jsonString;
}

// --- States ---

sealed class DevSeedState {
  const DevSeedState();
}

final class DevSeedInitial extends DevSeedState {
  const DevSeedInitial();
}

final class DevSeedLoading extends DevSeedState {
  const DevSeedLoading(this.templateName);
  final String templateName;
}

final class DevSeedSuccess extends DevSeedState {
  const DevSeedSuccess();
}

final class DevSeedError extends DevSeedState {
  const DevSeedError(this.message);
  final String message;
}

// --- Bloc ---

class DevSeedBloc extends Bloc<DevSeedEvent, DevSeedState> {
  DevSeedBloc({
    required SeedService seedService,
  })  : _seedService = seedService,
        super(const DevSeedInitial()) {
    on<TemplateSeedRequested>(_onTemplateSeedRequested);
    on<JsonStringSeedRequested>(_onJsonStringSeedRequested);
  }

  final SeedService _seedService;

  Future<void> _onTemplateSeedRequested(
    TemplateSeedRequested event,
    Emitter<DevSeedState> emit,
  ) async {
    emit(const DevSeedLoading(''));
    try {
      final jsonString = await rootBundle.loadString(event.assetPath);
      await _seedFromJson(jsonString, emit);
    } on Exception catch (e) {
      emit(DevSeedError('Failed to load template: $e'));
    }
  }

  Future<void> _onJsonStringSeedRequested(
    JsonStringSeedRequested event,
    Emitter<DevSeedState> emit,
  ) async {
    emit(const DevSeedLoading('Custom JSON'));
    await _seedFromJson(event.jsonString, emit);
  }

  Future<void> _seedFromJson(
    String jsonString,
    Emitter<DevSeedState> emit,
  ) async {
    final parseResult = SeedParser.parse(jsonString);

    switch (parseResult) {
      case Left(value: final failure):
        emit(DevSeedError(failure.message));
      case Right(value: final seedData):
        emit(DevSeedLoading(seedData.templateName));
        final seedResult = await _seedService.seed(seedData);
        switch (seedResult) {
          case Left(value: final failure):
            emit(DevSeedError(failure.message));
          case Right():
            emit(const DevSeedSuccess());
        }
    }
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add app/lib/src/dev/dev_seed_bloc.dart
git commit -m "feat(dev-seed): add DevSeedBloc with events and states"
```

---

### Task 5: JSON Template Assets

**Files:**
- Create: `app/assets/seeds/peluqueria_demo.json`
- Create: `app/assets/seeds/cafeteria_demo.json`
- Create: `app/assets/seeds/mix_demo.json`
- Modify: `app/pubspec.yaml` (add flutter assets section)

- [ ] **Step 1: Create peluqueria_demo.json**

```json
{
  "templateName": "Peluquería Demo",
  "businessConfig": {
    "nif": "12345678Z",
    "nombreRazon": "Peluquería Mollar S.L.",
    "nombreComercial": "Peluquería Mollar",
    "street": "Carrer de Sant Miquel 42",
    "postalCode": "07002",
    "city": "Palma",
    "province": "Illes Balears",
    "invoiceSeriesPrefix": "AF2",
    "installationNumber": "DEV-001",
    "softwareId": "MOLLAR-TPV-001",
    "softwareVersion": "1.0.0"
  },
  "categories": [
    { "id": "cat-cortes", "name": "Cortes", "color": 4282339765 },
    { "id": "cat-color", "name": "Coloración", "color": 4294940672 },
    { "id": "cat-tratamientos", "name": "Tratamientos", "color": 4283215696 },
    { "id": "cat-productos", "name": "Productos", "color": 4287349578 }
  ],
  "products": [
    { "id": "p-corte-cab", "name": "Corte caballero", "ticketName": "Corte cab.", "pvp": 15.00, "ivaType": "general", "categoryId": "cat-cortes" },
    { "id": "p-corte-sra", "name": "Corte señora", "ticketName": "Corte sra.", "pvp": 25.00, "ivaType": "general", "categoryId": "cat-cortes" },
    { "id": "p-corte-nino", "name": "Corte niño", "ticketName": "Corte niño", "pvp": 10.00, "ivaType": "general", "categoryId": "cat-cortes" },
    { "id": "p-tinte-raiz", "name": "Tinte raíz", "ticketName": "Tinte raíz", "pvp": 35.00, "ivaType": "general", "categoryId": "cat-color" },
    { "id": "p-mechas", "name": "Mechas completas", "ticketName": "Mechas", "pvp": 60.00, "ivaType": "general", "categoryId": "cat-color" },
    { "id": "p-bala-completa", "name": "Balayage completo", "ticketName": "Balayage", "pvp": 80.00, "ivaType": "general", "categoryId": "cat-color" },
    { "id": "p-keratina", "name": "Tratamiento keratina", "ticketName": "Keratina", "pvp": 45.00, "ivaType": "general", "categoryId": "cat-tratamientos" },
    { "id": "p-hidratacion", "name": "Hidratación profunda", "ticketName": "Hidratación", "pvp": 20.00, "ivaType": "general", "categoryId": "cat-tratamientos" },
    { "id": "p-lavado-peinado", "name": "Lavado y peinado", "ticketName": "Lav+peinado", "pvp": 18.00, "ivaType": "general", "categoryId": "cat-tratamientos" },
    { "id": "p-champu", "name": "Champú profesional", "ticketName": "Champú", "pvp": 12.50, "ivaType": "reducido", "categoryId": "cat-productos" },
    { "id": "p-mascarilla", "name": "Mascarilla capilar", "ticketName": "Mascarilla", "pvp": 15.90, "ivaType": "reducido", "categoryId": "cat-productos" },
    { "id": "p-aceite", "name": "Aceite argán", "ticketName": "Aceite", "pvp": 22.00, "ivaType": "reducido", "categoryId": "cat-productos" }
  ],
  "clients": [
    { "id": "cli-maria", "nif": "12345678Z", "name": "María García López", "street": "Carrer de Jaume III, 15", "postalCode": "07012", "city": "Palma", "province": "Illes Balears" },
    { "id": "cli-carlos", "nif": "87654321X", "name": "Carlos Ruiz Martín", "city": "Palma", "province": "Illes Balears" }
  ]
}
```

- [ ] **Step 2: Create cafeteria_demo.json**

```json
{
  "templateName": "Cafetería Demo",
  "businessConfig": {
    "nif": "12345678Z",
    "nombreRazon": "Cafetería Mollar S.L.",
    "nombreComercial": "Cafetería Mollar",
    "street": "Plaça Major 8",
    "postalCode": "07001",
    "city": "Palma",
    "province": "Illes Balears",
    "invoiceSeriesPrefix": "AF2",
    "installationNumber": "DEV-001",
    "softwareId": "MOLLAR-TPV-001",
    "softwareVersion": "1.0.0"
  },
  "categories": [
    { "id": "cat-cafes", "name": "Cafés", "color": 4284513675 },
    { "id": "cat-bebidas", "name": "Bebidas", "color": 4280391411 },
    { "id": "cat-tapas", "name": "Tapas", "color": 4294940672 },
    { "id": "cat-postres", "name": "Postres", "color": 4293467747 }
  ],
  "products": [
    { "id": "p-cafe-solo", "name": "Café solo", "ticketName": "Café solo", "pvp": 1.20, "ivaType": "reducido", "categoryId": "cat-cafes" },
    { "id": "p-cortado", "name": "Cortado", "ticketName": "Cortado", "pvp": 1.40, "ivaType": "reducido", "categoryId": "cat-cafes" },
    { "id": "p-cafe-leche", "name": "Café con leche", "ticketName": "Café c/leche", "pvp": 1.60, "ivaType": "reducido", "categoryId": "cat-cafes" },
    { "id": "p-cana", "name": "Caña de cerveza", "ticketName": "Caña", "pvp": 2.00, "ivaType": "general", "categoryId": "cat-bebidas" },
    { "id": "p-agua", "name": "Agua mineral", "ticketName": "Agua", "pvp": 1.50, "ivaType": "reducido", "categoryId": "cat-bebidas" },
    { "id": "p-refresco", "name": "Refresco", "ticketName": "Refresco", "pvp": 2.20, "ivaType": "reducido", "categoryId": "cat-bebidas" },
    { "id": "p-zumo", "name": "Zumo natural naranja", "ticketName": "Zumo nat.", "pvp": 3.50, "ivaType": "reducido", "categoryId": "cat-bebidas" },
    { "id": "p-tostada", "name": "Tostada con tomate", "ticketName": "Tostada tom.", "pvp": 2.50, "ivaType": "reducido", "categoryId": "cat-tapas" },
    { "id": "p-pincho-tortilla", "name": "Pincho de tortilla", "ticketName": "Pincho tort.", "pvp": 3.00, "ivaType": "reducido", "categoryId": "cat-tapas" },
    { "id": "p-bocadillo", "name": "Bocadillo jamón", "ticketName": "Boc. jamón", "pvp": 4.50, "ivaType": "reducido", "categoryId": "cat-tapas" },
    { "id": "p-tarta-queso", "name": "Tarta de queso", "ticketName": "Tarta queso", "pvp": 4.00, "ivaType": "reducido", "categoryId": "cat-postres" },
    { "id": "p-croissant", "name": "Croissant", "ticketName": "Croissant", "pvp": 2.00, "ivaType": "reducido", "categoryId": "cat-postres" }
  ],
  "clients": [
    { "id": "cli-ana", "nif": "12345678Z", "name": "Ana Pérez Soler", "city": "Palma", "province": "Illes Balears" },
    { "id": "cli-pedro", "nif": "87654321X", "name": "Pedro Fernández Roca", "street": "Avinguda Gabriel Alomar 20", "postalCode": "07006", "city": "Palma", "province": "Illes Balears" }
  ]
}
```

- [ ] **Step 3: Create mix_demo.json**

```json
{
  "templateName": "Mix Demo",
  "businessConfig": {
    "nif": "12345678Z",
    "nombreRazon": "Negocio Demo S.L.",
    "nombreComercial": "Demo Mollar",
    "street": "Carrer dels Oms 12",
    "postalCode": "07003",
    "city": "Palma",
    "province": "Illes Balears",
    "invoiceSeriesPrefix": "AF2",
    "installationNumber": "DEV-001",
    "softwareId": "MOLLAR-TPV-001",
    "softwareVersion": "1.0.0"
  },
  "categories": [
    { "id": "cat-cortes", "name": "Cortes", "color": 4282339765 },
    { "id": "cat-color", "name": "Coloración", "color": 4294940672 },
    { "id": "cat-cafes", "name": "Cafés", "color": 4284513675 },
    { "id": "cat-bebidas", "name": "Bebidas", "color": 4280391411 },
    { "id": "cat-otros", "name": "Otros servicios", "color": 4287349578 }
  ],
  "products": [
    { "id": "p-corte-cab", "name": "Corte caballero", "ticketName": "Corte cab.", "pvp": 15.00, "ivaType": "general", "categoryId": "cat-cortes" },
    { "id": "p-corte-sra", "name": "Corte señora", "ticketName": "Corte sra.", "pvp": 25.00, "ivaType": "general", "categoryId": "cat-cortes" },
    { "id": "p-tinte", "name": "Tinte raíz", "ticketName": "Tinte", "pvp": 35.00, "ivaType": "general", "categoryId": "cat-color" },
    { "id": "p-mechas", "name": "Mechas completas", "ticketName": "Mechas", "pvp": 60.00, "ivaType": "general", "categoryId": "cat-color" },
    { "id": "p-cafe-solo", "name": "Café solo", "ticketName": "Café solo", "pvp": 1.20, "ivaType": "reducido", "categoryId": "cat-cafes" },
    { "id": "p-cafe-leche", "name": "Café con leche", "ticketName": "Café c/leche", "pvp": 1.60, "ivaType": "reducido", "categoryId": "cat-cafes" },
    { "id": "p-cortado", "name": "Cortado", "ticketName": "Cortado", "pvp": 1.40, "ivaType": "reducido", "categoryId": "cat-cafes" },
    { "id": "p-cana", "name": "Caña de cerveza", "ticketName": "Caña", "pvp": 2.00, "ivaType": "general", "categoryId": "cat-bebidas" },
    { "id": "p-agua", "name": "Agua mineral", "ticketName": "Agua", "pvp": 1.50, "ivaType": "reducido", "categoryId": "cat-bebidas" },
    { "id": "p-refresco", "name": "Refresco", "ticketName": "Refresco", "pvp": 2.20, "ivaType": "reducido", "categoryId": "cat-bebidas" },
    { "id": "p-lavado", "name": "Lavado y peinado", "ticketName": "Lav+peinado", "pvp": 18.00, "ivaType": "general", "categoryId": "cat-otros" },
    { "id": "p-manicura", "name": "Manicura básica", "ticketName": "Manicura", "pvp": 20.00, "ivaType": "general", "categoryId": "cat-otros" },
    { "id": "p-depilacion", "name": "Depilación cejas", "ticketName": "Dep. cejas", "pvp": 8.00, "ivaType": "general", "categoryId": "cat-otros" },
    { "id": "p-tostada", "name": "Tostada con tomate", "ticketName": "Tostada tom.", "pvp": 2.50, "ivaType": "reducido", "categoryId": "cat-otros" },
    { "id": "p-croissant", "name": "Croissant", "ticketName": "Croissant", "pvp": 2.00, "ivaType": "reducido", "categoryId": "cat-otros" }
  ],
  "clients": [
    { "id": "cli-maria", "nif": "12345678Z", "name": "María García López", "street": "Carrer de Jaume III, 15", "postalCode": "07012", "city": "Palma", "province": "Illes Balears" },
    { "id": "cli-carlos", "nif": "87654321X", "name": "Carlos Ruiz Martín", "city": "Palma", "province": "Illes Balears" },
    { "id": "cli-ana", "nif": "11111111H", "name": "Ana Pérez Soler", "street": "Avinguda Gabriel Alomar 20", "postalCode": "07006", "city": "Palma", "province": "Illes Balears" }
  ]
}
```

- [ ] **Step 4: Update app/pubspec.yaml**

In `app/pubspec.yaml`:

1. Move `fpdart: ^1.1.0` from `dev_dependencies` to `dependencies` (SeedParser/SeedService in `lib/` need it at runtime):

```yaml
dependencies:
  # ... existing deps ...
  fpdart: ^1.1.0
```

2. Add assets under the `flutter:` section:

```yaml
flutter:
  uses-material-design: true
  assets:
    - assets/seeds/
```

- [ ] **Step 5: Commit**

```bash
git add app/assets/seeds/ app/pubspec.yaml
git commit -m "feat(dev-seed): add JSON template assets"
```

---

### Task 6: DevSeedPage UI

**Files:**
- Create: `app/lib/src/dev/dev_seed_page.dart`

- [ ] **Step 1: Create the DevSeedPage**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:get_it/get_it.dart';
import 'package:mollar_tpv/src/router/onboarding_guard.dart';

import 'dev_seed_bloc.dart';

/// Available seed templates with their display info.
enum SeedTemplate {
  peluqueria(
    label: 'Peluquería Demo',
    subtitle: '4 categorías, 12 productos, 2 clientes',
    assetPath: 'assets/seeds/peluqueria_demo.json',
    icon: Icons.content_cut,
  ),
  cafeteria(
    label: 'Cafetería Demo',
    subtitle: '4 categorías, 12 productos, 2 clientes',
    assetPath: 'assets/seeds/cafeteria_demo.json',
    icon: Icons.local_cafe,
  ),
  mix(
    label: 'Mix Demo',
    subtitle: '5 categorías, 15 productos, 3 clientes',
    assetPath: 'assets/seeds/mix_demo.json',
    icon: Icons.shuffle,
  );

  const SeedTemplate({
    required this.label,
    required this.subtitle,
    required this.assetPath,
    required this.icon,
  });

  final String label;
  final String subtitle;
  final String assetPath;
  final IconData icon;
}

class DevSeedPage extends StatelessWidget {
  const DevSeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<DevSeedBloc, DevSeedState>(
      listener: (context, state) {
        switch (state) {
          case DevSeedSuccess():
            GetIt.instance<OnboardingGuard>().markConfigured();
            context.go('/');
          case DevSeedError(:final message):
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          case _:
            break;
        }
      },
      child: Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: BlocBuilder<DevSeedBloc, DevSeedState>(
                builder: (context, state) {
                  final isLoading = state is DevSeedLoading;
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Icon(
                        Icons.developer_mode,
                        size: 48,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Dev Seed Setup',
                        style: Theme.of(context).textTheme.headlineMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Populate the app with sample data',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),

                      // --- Templates ---
                      Text(
                        'Templates',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      for (final template in SeedTemplate.values) ...[
                        _TemplateCard(
                          template: template,
                          enabled: !isLoading,
                          onTap: () => context.read<DevSeedBloc>().add(
                                TemplateSeedRequested(template.assetPath),
                              ),
                        ),
                        const SizedBox(height: 8),
                      ],

                      const SizedBox(height: 16),

                      // --- Custom JSON ---
                      Text(
                        'Custom',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: isLoading ? null : () => _importJson(context),
                        icon: const Icon(Icons.file_open),
                        label: const Text('Import from JSON'),
                      ),

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // --- Skip ---
                      TextButton(
                        onPressed: isLoading
                            ? null
                            : () => context.go('/settings/business'),
                        child: const Text('Skip — start empty'),
                      ),

                      // --- Loading indicator ---
                      if (isLoading) ...[
                        const SizedBox(height: 24),
                        const Center(child: CircularProgressIndicator()),
                        const SizedBox(height: 8),
                        Text(
                          'Seeding ${(state as DevSeedLoading).templateName}...',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _importJson(BuildContext context) async {
    // For now, show a dialog with a text field to paste JSON.
    // A file picker can be added later as an enhancement.
    final controller = TextEditingController();
    final json = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Paste JSON'),
        content: TextField(
          controller: controller,
          maxLines: 10,
          decoration: const InputDecoration(
            hintText: 'Paste your seed JSON here...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (json != null && json.isNotEmpty && context.mounted) {
      context.read<DevSeedBloc>().add(JsonStringSeedRequested(json));
    }
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({
    required this.template,
    required this.enabled,
    required this.onTap,
  });

  final SeedTemplate template;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(template.icon),
        title: Text(template.label),
        subtitle: Text(template.subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        enabled: enabled,
        onTap: onTap,
      ),
    );
  }
}
```

- [ ] **Step 2: Commit**

```bash
git add app/lib/src/dev/dev_seed_page.dart
git commit -m "feat(dev-seed): add DevSeedPage UI"
```

---

### Task 7: DI Registration (dev-only)

**Files:**
- Modify: `app/lib/src/di/injection.dart`

- [ ] **Step 1: Add dev-only registrations at the end of initDependencies**

Add after the OnboardingGuard/StartupChainVerifier block (after line 68 in `injection.dart`):

```dart
// --- Dev: Seed Service (dev mode only) ---
if (config.environment == AppEnvironment.dev) {
  sl
    ..registerLazySingleton(
      () => SeedService(
        businessConfigRepository: sl<BusinessConfigRepository>(),
        categoryRepository: sl<CategoryRepository>(),
        productRepository: sl<ProductRepository>(),
        clientRepository: sl<ClientRepository>(),
      ),
    )
    ..registerFactory(
      () => DevSeedBloc(seedService: sl<SeedService>()),
    );
}
```

Add these imports at the top of `injection.dart`:

```dart
import 'package:mollar_catalog_domain/mollar_catalog_domain.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_network/mollar_network.dart'; // for AppEnvironment
import 'package:mollar_tpv/src/dev/dev_seed_bloc.dart';
import 'package:mollar_tpv/src/dev/seed_service.dart';
```

Note: `EnvironmentConfig` is already imported via `mollar_network`. Check if `mollar_catalog_domain` and `mollar_client_domain` imports already exist — add only what's missing.

- [ ] **Step 2: Commit**

```bash
git add app/lib/src/di/injection.dart
git commit -m "feat(dev-seed): register SeedService and DevSeedBloc in DI (dev only)"
```

---

### Task 8: Router Integration

**Files:**
- Modify: `app/lib/src/router/app_router.dart`

- [ ] **Step 1: Add dev-seed route and modify redirect logic**

Add import at top:

```dart
import 'package:mollar_network/mollar_network.dart';
import 'package:mollar_tpv/src/dev/dev_seed_bloc.dart';
import 'package:mollar_tpv/src/dev/dev_seed_page.dart';
```

Modify `AppRouter.init` to accept `EnvironmentConfig`:

Change signature from:
```dart
static void init(OnboardingGuard guard) {
```
to:
```dart
static void init(OnboardingGuard guard, {required EnvironmentConfig config}) {
```

Modify the redirect logic (lines 31-38) to:

```dart
redirect: (context, state) {
  final location = state.matchedLocation;
  final onSettings = location.startsWith(SettingsRoutes.basePath);
  final onDevSeed = location == '/dev-seed';

  if (!guard.isConfigured && !onSettings && !onDevSeed) {
    if (config.environment == AppEnvironment.dev) {
      return '/dev-seed';
    }
    return '${SettingsRoutes.basePath}/${SettingsRoutes.businessPath}';
  }
  return null;
},
```

Add the `/dev-seed` route inside the `routes` list (before the POS route, only in dev mode). Add it conditionally:

```dart
routes: [
  // --- Dev: Seed screen (dev mode only) ---
  if (config.environment == AppEnvironment.dev)
    GoRoute(
      path: '/dev-seed',
      name: 'devSeed',
      pageBuilder: (context, state) => _noTransition(
        state,
        BlocProvider(
          create: (_) => GetIt.instance<DevSeedBloc>(),
          child: const DevSeedPage(),
        ),
      ),
    ),

  // --- Feature: POS (main screen) ---
  // ... existing routes
```

- [ ] **Step 2: Update bootstrap.dart to pass config to router**

In `app/lib/src/bootstrap.dart`, change line 39 from:

```dart
AppRouter.init(guard);
```

to:

```dart
AppRouter.init(guard, config: sl<EnvironmentConfig>());
```

- [ ] **Step 3: Verify the app compiles**

Run: `cd app && flutter analyze`
Expected: No errors.

- [ ] **Step 4: Commit**

```bash
git add app/lib/src/router/app_router.dart app/lib/src/bootstrap.dart
git commit -m "feat(dev-seed): integrate /dev-seed route and redirect logic"
```

---

### Task 9: Manual Smoke Test

- [ ] **Step 1: Delete the local database to simulate first launch**

```bash
# The DB file is at ~/Documents/mollar_tpv.db (macOS)
# Or simply increment schema version in app_database.dart to trigger destructive migration
```

- [ ] **Step 2: Run the app in dev mode**

Run: `cd app && flutter run -d macos` (or your preferred device)

Expected behavior:
1. App launches → OnboardingGuard detects no config → redirects to `/dev-seed`
2. You see the Dev Seed Setup screen with 3 template cards, Import JSON button, and Skip
3. Tap "Peluquería Demo" → loading indicator → redirects to POS
4. POS shows 4 categories, 12 products populated
5. Navigate to Clients → 2 clients visible
6. Navigate to Settings → Business config filled in

- [ ] **Step 3: Test "Skip" flow**

Delete DB again, relaunch:
1. Tap "Skip — start empty"
2. Should navigate to `/settings/business` (normal onboarding)

- [ ] **Step 4: Test JSON import**

Delete DB again, relaunch:
1. Tap "Import from JSON"
2. Paste contents of one of the template JSONs
3. Should seed and navigate to POS

---

### Task 10: Run Full Test Suite

- [ ] **Step 1: Run all tests across monorepo**

Run: `melos run test`
Expected: All existing tests pass. No regressions.

- [ ] **Step 2: Run analyze across monorepo**

Run: `melos run analyze`
Expected: No new warnings or errors.

- [ ] **Step 3: Final commit if any fixes needed**

```bash
git add -A
git commit -m "fix(dev-seed): address test/lint issues"
```
