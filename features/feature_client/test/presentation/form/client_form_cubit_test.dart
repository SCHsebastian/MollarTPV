import 'package:bloc_test/bloc_test.dart';
import 'package:feature_client/src/domain/usecases/create_client_use_case.dart';
import 'package:feature_client/src/domain/usecases/update_client_use_case.dart';
import 'package:feature_client/src/presentation/form/client_form_cubit.dart';
import 'package:feature_client/src/presentation/form/client_form_state.dart';
import 'package:feature_client/src/presentation/form/inputs/name_input.dart';
import 'package:feature_client/src/presentation/form/inputs/nif_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:formz/formz.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_client_domain/mollar_client_domain.dart';
import 'package:mollar_core/mollar_core.dart';

class MockCreateClientUseCase extends Mock implements CreateClientUseCase {}

class MockUpdateClientUseCase extends Mock implements UpdateClientUseCase {}

void main() {
  late MockCreateClientUseCase mockCreate;
  late MockUpdateClientUseCase mockUpdate;

  final testNif = SpanishTaxId.parse('12345678Z').getOrElse(
    (_) => throw StateError('invalid NIF'),
  );
  final testName = ClientName.fromTrusted('María García');

  final testClient = Client(
    id: 'client-1',
    nif: testNif,
    name: testName,
  );

  setUp(() {
    mockCreate = MockCreateClientUseCase();
    mockUpdate = MockUpdateClientUseCase();
    registerFallbackValue(
      CreateClientParams(nif: testNif, name: testName),
    );
    registerFallbackValue(
      UpdateClientParams(id: '', nif: testNif, name: testName),
    );
  });

  ClientFormCubit buildCubit() => ClientFormCubit(
        createClientUseCase: mockCreate,
        updateClientUseCase: mockUpdate,
      );

  group('initial state', () {
    test('all inputs are pure and status is initial', () {
      final cubit = buildCubit();
      expect(cubit.state.nif.isPure, isTrue);
      expect(cubit.state.name.isPure, isTrue);
      expect(cubit.state.status, FormzSubmissionStatus.initial);
      expect(cubit.state.isEditing, isFalse);
      cubit.close();
    });
  });

  // ---------------------------------------------------------------------------
  // Field changes
  // ---------------------------------------------------------------------------
  group('field changes', () {
    blocTest<ClientFormCubit, ClientFormState>(
      'onNifChanged emits dirty NifInput',
      build: buildCubit,
      act: (cubit) => cubit.onNifChanged('12345678Z'),
      expect: () => [
        isA<ClientFormState>().having(
          (s) => s.nif,
          'nif',
          const NifInput.dirty('12345678Z'),
        ),
      ],
    );

    blocTest<ClientFormCubit, ClientFormState>(
      'onNameChanged emits dirty NameInput',
      build: buildCubit,
      act: (cubit) => cubit.onNameChanged('Ana Pérez'),
      expect: () => [
        isA<ClientFormState>().having(
          (s) => s.name,
          'name',
          const NameInput.dirty('Ana Pérez'),
        ),
      ],
    );

    blocTest<ClientFormCubit, ClientFormState>(
      'onStreetChanged updates street',
      build: buildCubit,
      act: (cubit) => cubit.onStreetChanged('Calle Mayor 1'),
      expect: () => [
        isA<ClientFormState>()
            .having((s) => s.street, 'street', 'Calle Mayor 1'),
      ],
    );

    blocTest<ClientFormCubit, ClientFormState>(
      'onCityChanged updates city',
      build: buildCubit,
      act: (cubit) => cubit.onCityChanged('Madrid'),
      expect: () => [
        isA<ClientFormState>().having((s) => s.city, 'city', 'Madrid'),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // initialize (edit mode)
  // ---------------------------------------------------------------------------
  group('initialize', () {
    blocTest<ClientFormCubit, ClientFormState>(
      'pre-populates fields and sets isEditing',
      build: buildCubit,
      act: (cubit) => cubit.initialize(testClient),
      expect: () => [
        isA<ClientFormState>()
            .having((s) => s.isEditing, 'isEditing', isTrue)
            .having((s) => s.editingClientId, 'editingClientId', 'client-1')
            .having((s) => s.nif.value, 'nif.value', testNif.value)
            .having((s) => s.name.value, 'name.value', testName.value),
      ],
    );
  });

  // ---------------------------------------------------------------------------
  // submit (create mode)
  // ---------------------------------------------------------------------------
  group('submit — create mode', () {
    blocTest<ClientFormCubit, ClientFormState>(
      'emits inProgress then success on successful create',
      setUp: () {
        when(() => mockCreate(any()))
            .thenAnswer((_) async => Right(testClient));
      },
      build: buildCubit,
      act: (cubit) async {
        cubit.onNifChanged('12345678Z');
        cubit.onNameChanged('María García');
        await cubit.submit();
      },
      expect: () => [
        // nif change
        isA<ClientFormState>(),
        // name change
        isA<ClientFormState>(),
        // validation pass (all dirty)
        isA<ClientFormState>(),
        // inProgress
        isA<ClientFormState>().having(
          (s) => s.status,
          'status',
          FormzSubmissionStatus.inProgress,
        ),
        // success
        isA<ClientFormState>().having(
          (s) => s.status,
          'status',
          FormzSubmissionStatus.success,
        ),
      ],
      verify: (_) => verify(() => mockCreate(any())).called(1),
    );

    blocTest<ClientFormCubit, ClientFormState>(
      'emits failure state when create fails',
      setUp: () {
        when(() => mockCreate(any())).thenAnswer(
          (_) async => const Left(CacheFailure('db error')),
        );
      },
      build: buildCubit,
      act: (cubit) async {
        cubit.onNifChanged('12345678Z');
        cubit.onNameChanged('María García');
        await cubit.submit();
      },
      expect: () => [
        isA<ClientFormState>(),
        isA<ClientFormState>(),
        isA<ClientFormState>(),
        isA<ClientFormState>().having(
          (s) => s.status,
          'status',
          FormzSubmissionStatus.inProgress,
        ),
        isA<ClientFormState>()
            .having(
              (s) => s.status,
              'status',
              FormzSubmissionStatus.failure,
            )
            .having((s) => s.submissionError, 'submissionError', isNotNull),
      ],
    );

    blocTest<ClientFormCubit, ClientFormState>(
      'does not call create when form is invalid',
      build: buildCubit,
      // no nif, no name — form is invalid
      act: (cubit) => cubit.submit(),
      verify: (_) => verifyNever(() => mockCreate(any())),
    );
  });

  // ---------------------------------------------------------------------------
  // submit (update mode)
  // ---------------------------------------------------------------------------
  group('submit — update mode', () {
    blocTest<ClientFormCubit, ClientFormState>(
      'calls updateClient when in edit mode',
      setUp: () {
        when(() => mockUpdate(any()))
            .thenAnswer((_) async => Right(testClient));
      },
      build: buildCubit,
      act: (cubit) async {
        cubit.initialize(testClient);
        await cubit.submit();
      },
      verify: (_) {
        verify(() => mockUpdate(any())).called(1);
        verifyNever(() => mockCreate(any()));
      },
    );
  });
}
