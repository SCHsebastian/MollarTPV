import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/get_invoices_use_case.dart';

class MockInvoiceRepository extends Mock implements InvoiceRepository {}

void main() {
  late GetInvoicesUseCase useCase;
  late MockInvoiceRepository mockRepository;

  setUp(() {
    mockRepository = MockInvoiceRepository();
    useCase = GetInvoicesUseCase(mockRepository);
  });

  test('should return list of invoices from repository', () async {
    // Arrange
    const params = GetInvoicesParams();
    final invoices = <Invoice>[];

    when(() => mockRepository.getInvoices(
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
          statuses: any(named: 'statuses'),
        )).thenAnswer((_) async => Right(invoices));

    // Act
    final result = await useCase(params);

    // Assert
    expect(result, Right<Failure, List<Invoice>>(invoices));
    verify(() => mockRepository.getInvoices(
          startDate: null,
          endDate: null,
          statuses: const [],
        )).called(1);
  });

  test('should return failure when repository fails', () async {
    // Arrange
    const params = GetInvoicesParams();

    when(() => mockRepository.getInvoices(
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
          statuses: any(named: 'statuses'),
        )).thenAnswer((_) async => const Left(CacheFailure('db error')));

    // Act
    final result = await useCase(params);

    // Assert
    expect(result.isLeft(), true);
  });

  test('should pass date filters to repository', () async {
    // Arrange
    final start = DateTime(2026, 1, 1);
    final end = DateTime(2026, 3, 31);
    final params = GetInvoicesParams(
      startDate: start,
      endDate: end,
      statuses: [InvoiceStatus.issued],
    );

    when(() => mockRepository.getInvoices(
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
          statuses: any(named: 'statuses'),
        )).thenAnswer((_) async => const Right([]));

    // Act
    await useCase(params);

    // Assert
    verify(() => mockRepository.getInvoices(
          startDate: start,
          endDate: end,
          statuses: [InvoiceStatus.issued],
        )).called(1);
  });
}
