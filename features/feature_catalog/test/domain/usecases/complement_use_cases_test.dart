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
    registerFallbackValue(
      const Complement(
        id: '',
        name: '',
        ticketName: '',
        price: 0,
        categoryId: '',
        sortOrder: 0,
      ),
    );
  });

  group('GetComplementsUseCase', () {
    late GetComplementsUseCase useCase;
    setUp(() => useCase = GetComplementsUseCase(mockRepo));

    test('returns complements for a category', () async {
      const complements = [
        Complement(
          id: 'c-1',
          name: 'Extra cheese',
          ticketName: 'Extra cheese',
          price: 1.5,
          categoryId: 'cat-1',
          sortOrder: 0,
        ),
      ];
      when(() => mockRepo.getComplementsByCategory('cat-1'))
          .thenAnswer((_) async => const Right(complements));
      final result =
          await useCase(const GetComplementsParams(categoryId: 'cat-1'));
      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (list) => expect(list, complements),
      );
      verify(() => mockRepo.getComplementsByCategory('cat-1')).called(1);
    });

    test('returns failure on error', () async {
      when(() => mockRepo.getComplementsByCategory('cat-1'))
          .thenAnswer((_) async => const Left(CacheFailure()));
      final result =
          await useCase(const GetComplementsParams(categoryId: 'cat-1'));
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<CacheFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('CreateComplementUseCase', () {
    late CreateComplementUseCase useCase;
    setUp(() => useCase = CreateComplementUseCase(mockRepo));

    test('creates complement with valid data', () async {
      when(() => mockRepo.createComplement(any())).thenAnswer(
        (_) async => const Right(
          Complement(
            id: 'id',
            name: 'Extra cheese',
            ticketName: 'Extra cheese',
            price: 1.5,
            categoryId: 'cat-1',
            sortOrder: 0,
          ),
        ),
      );
      final result = await useCase(
        const CreateComplementParams(
          name: 'Extra cheese',
          ticketName: '',
          price: 1.5,
          categoryId: 'cat-1',
          sortOrder: 0,
        ),
      );
      expect(result.isRight(), isTrue);
      final captured =
          verify(() => mockRepo.createComplement(captureAny())).captured.single
              as Complement;
      expect(captured.name, 'Extra cheese');
      expect(captured.ticketName, 'Extra cheese'); // defaults to name
      expect(captured.price, 1.5);
      expect(captured.categoryId, 'cat-1');
      expect(captured.id, isNotEmpty);
    });

    test('returns ValidationFailure when name is blank', () async {
      final result = await useCase(
        const CreateComplementParams(
          name: '   ',
          ticketName: '',
          price: 1.5,
          categoryId: 'cat-1',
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
        const CreateComplementParams(
          name: 'Extra cheese',
          ticketName: '',
          price: 0,
          categoryId: 'cat-1',
          sortOrder: 0,
        ),
      );
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('uses provided ticketName when not blank', () async {
      when(() => mockRepo.createComplement(any())).thenAnswer(
        (_) async => const Right(
          Complement(
            id: 'id',
            name: 'Extra cheese',
            ticketName: 'Ext. cheese',
            price: 1.5,
            categoryId: 'cat-1',
            sortOrder: 0,
          ),
        ),
      );
      await useCase(
        const CreateComplementParams(
          name: 'Extra cheese',
          ticketName: 'Ext. cheese',
          price: 1.5,
          categoryId: 'cat-1',
          sortOrder: 0,
        ),
      );
      final captured =
          verify(() => mockRepo.createComplement(captureAny())).captured.single
              as Complement;
      expect(captured.ticketName, 'Ext. cheese');
    });
  });

  group('UpdateComplementUseCase', () {
    late UpdateComplementUseCase useCase;
    setUp(() => useCase = UpdateComplementUseCase(mockRepo));

    test('updates complement with valid data', () async {
      const complement = Complement(
        id: 'c-1',
        name: 'Extra cheese',
        ticketName: 'Extra cheese',
        price: 2.0,
        categoryId: 'cat-1',
        sortOrder: 0,
      );
      when(() => mockRepo.updateComplement(any()))
          .thenAnswer((_) async => const Right(complement));
      final result = await useCase(complement);
      expect(result.isRight(), isTrue);
      verify(() => mockRepo.updateComplement(complement)).called(1);
    });

    test('returns ValidationFailure when name is blank', () async {
      const complement = Complement(
        id: 'c-1',
        name: '',
        ticketName: 'Something',
        price: 2.0,
        categoryId: 'cat-1',
        sortOrder: 0,
      );
      final result = await useCase(complement);
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });

    test('returns ValidationFailure when price is zero', () async {
      const complement = Complement(
        id: 'c-1',
        name: 'Extra cheese',
        ticketName: 'Extra cheese',
        price: 0,
        categoryId: 'cat-1',
        sortOrder: 0,
      );
      final result = await useCase(complement);
      expect(result.isLeft(), isTrue);
      result.fold(
        (f) => expect(f, isA<ValidationFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('DeleteComplementUseCase', () {
    late DeleteComplementUseCase useCase;
    setUp(() => useCase = DeleteComplementUseCase(mockRepo));

    test('delegates deletion to repository with given id', () async {
      when(() => mockRepo.deleteComplement('c-1'))
          .thenAnswer((_) async => const Right(unit));
      final result = await useCase('c-1');
      expect(result.isRight(), isTrue);
      verify(() => mockRepo.deleteComplement('c-1')).called(1);
    });
  });
}
