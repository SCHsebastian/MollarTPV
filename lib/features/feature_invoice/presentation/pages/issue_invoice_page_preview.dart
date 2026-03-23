import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/core/design_system/previews/app_preview.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/repositories/invoice_repository.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/usecases/issue_invoice_use_case.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/bloc/invoice_bloc.dart';
import 'package:mollar_tpv/features/feature_invoice/presentation/pages/issue_invoice_page.dart';

// ---------------------------------------------------------------------------
// Fakes — private to this preview file, kept minimal.
// Same idea as creating a fake ViewModel in a Compose @Preview.
// ---------------------------------------------------------------------------

class _FakeInvoiceRepository implements InvoiceRepository {
  @override
  Future<Either<Failure, Invoice>> issueInvoice({
    required List<InvoiceLineItem> lineItems,
  }) async {
    return Right(
      Invoice(
        id: 'preview-001',
        lineItems: lineItems,
        issuedAt: DateTime.now(),
        status: InvoiceStatus.issued,
      ),
    );
  }

  @override
  Future<Either<Failure, List<Invoice>>> getInvoices({
    required DateTime? startDate,
    required DateTime? endDate,
    required List<InvoiceStatus> statuses,
  }) async =>
      const Right([]);

  @override
  Future<Either<Failure, Invoice>> getInvoiceById(String invoiceId) async =>
      const Left(CacheFailure('Not implemented in preview'));

  @override
  Future<Either<Failure, void>> voidInvoice(String invoiceId) async =>
      const Right(null);

  @override
  Future<Either<Failure, String>> exportInvoiceToPdf(String invoiceId) async =>
      const Right('preview-export.pdf');
}

class _FakeIssueInvoiceUseCase extends IssueInvoiceUseCase {
  _FakeIssueInvoiceUseCase() : super(_FakeInvoiceRepository());
}

// ---------------------------------------------------------------------------
// Preview
// ---------------------------------------------------------------------------

@AppPreview()
Widget issueInvoicePagePreview() {
  return BlocProvider(
    create: (_) =>
        InvoiceBloc(issueInvoiceUseCase: _FakeIssueInvoiceUseCase()),
    child: const IssueInvoicePage(),
  );
}
