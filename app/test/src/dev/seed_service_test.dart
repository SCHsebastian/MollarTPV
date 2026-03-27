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

class MockComplementRepository extends Mock implements ComplementRepository {}

class MockClientRepository extends Mock implements ClientRepository {}

class FakeBusinessConfig extends Fake implements BusinessConfig {}
class FakeCategory extends Fake implements Category {}
class FakeProduct extends Fake implements Product {}
class FakeComplement extends Fake implements Complement {}
class FakeClient extends Fake implements Client {}

void main() {
  late SeedService service;
  late MockBusinessConfigRepository businessRepo;
  late MockCategoryRepository categoryRepo;
  late MockProductRepository productRepo;
  late MockComplementRepository complementRepo;
  late MockClientRepository clientRepo;

  final testNif = SpanishTaxId.parse('12345678Z').getOrElse((_) => throw Error());

  final testConfig = BusinessConfig(
    nif: testNif,
    nombreRazon: 'Test S.L.',
    street: 'Calle Test 1',
    postalCode: '07001',
    city: 'Palma',
    province: Province.fromCode('07')!,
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
  const testComplement = Complement(
    id: 'comp-1',
    name: 'Leche de avena',
    ticketName: 'Avena',
    price: 0.30,
    categoryId: 'cat-1',
    sortOrder: 0,
  );
  final testClient = Client(id: 'cli-1', nif: testNif, name: 'Test Client');

  setUpAll(() {
    registerFallbackValue(FakeBusinessConfig());
    registerFallbackValue(FakeCategory());
    registerFallbackValue(FakeProduct());
    registerFallbackValue(FakeComplement());
    registerFallbackValue(FakeClient());
  });

  setUp(() {
    businessRepo = MockBusinessConfigRepository();
    categoryRepo = MockCategoryRepository();
    productRepo = MockProductRepository();
    complementRepo = MockComplementRepository();
    clientRepo = MockClientRepository();
    service = SeedService(
      businessConfigRepository: businessRepo,
      categoryRepository: categoryRepo,
      productRepository: productRepo,
      complementRepository: complementRepo,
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
    when(() => complementRepo.createComplement(any()))
        .thenAnswer((_) async => Right(testComplement));
    when(() => clientRepo.createClient(any()))
        .thenAnswer((_) async => Right(testClient));

    final seedData = SeedData(
      templateName: 'Test',
      businessConfig: testConfig,
      categories: [testCategory],
      products: [testProduct],
      complements: [testComplement],
      clients: [testClient],
    );

    final result = await service.seed(seedData);

    expect(result.isRight(), isTrue);

    verifyInOrder([
      () => businessRepo.saveConfig(testConfig),
      () => categoryRepo.createCategory(testCategory),
      () => productRepo.createProduct(testProduct),
      () => complementRepo.createComplement(testComplement),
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
    verifyNever(() => complementRepo.createComplement(any()));
    verifyNever(() => clientRepo.createClient(any()));
  });
}
