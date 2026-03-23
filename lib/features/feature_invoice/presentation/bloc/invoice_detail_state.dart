import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/core/core_domain/failures/failure.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';

part 'invoice_detail_state.freezed.dart';

/// Immutable states emitted by [InvoiceDetailBloc].
@freezed
sealed class InvoiceDetailState with _$InvoiceDetailState {
  const factory InvoiceDetailState.initial() = InvoiceDetailInitial;

  const factory InvoiceDetailState.loading() = InvoiceDetailLoading;

  const factory InvoiceDetailState.loaded(Invoice invoice) =
      InvoiceDetailLoaded;

  const factory InvoiceDetailState.actionInProgress(Invoice invoice) =
      InvoiceDetailActionInProgress;

  const factory InvoiceDetailState.actionSuccess({
    required Invoice invoice,
    required String message,
  }) = InvoiceDetailActionSuccess;

  const factory InvoiceDetailState.error(Failure failure) =
      InvoiceDetailError;
}
