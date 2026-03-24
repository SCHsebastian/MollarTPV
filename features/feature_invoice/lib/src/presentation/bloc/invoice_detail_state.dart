import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_core/mollar_core.dart';
import 'package:mollar_invoice_domain/mollar_invoice_domain.dart';

part 'invoice_detail_state.freezed.dart';

/// Immutable states emitted by [InvoiceDetailBloc].
@freezed
sealed class InvoiceDetailState with _$InvoiceDetailState {
  const factory InvoiceDetailState.initial() = InvoiceDetailInitial;

  const factory InvoiceDetailState.loading() = InvoiceDetailLoading;

  const factory InvoiceDetailState.loaded({
    required Invoice invoice,
    @Default('') String nif,
  }) = InvoiceDetailLoaded;

  const factory InvoiceDetailState.actionInProgress({
    required Invoice invoice,
    @Default('') String nif,
  }) = InvoiceDetailActionInProgress;

  const factory InvoiceDetailState.actionSuccess({
    required Invoice invoice,
    required String message,
    @Default('') String nif,
  }) = InvoiceDetailActionSuccess;

  const factory InvoiceDetailState.error(Failure failure) =
      InvoiceDetailError;
}
