import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mollar_tpv/features/feature_invoice/domain/entities/invoice.dart';

part 'invoice_state.freezed.dart';

/// Immutable UI states emitted by the invoice BLoC.
@freezed
sealed class InvoiceState with _$InvoiceState {
  /// Initial state — the form is ready for input.
  const factory InvoiceState.initial() = InvoiceInitial;

  /// The invoice is being processed (saving to storage).
  const factory InvoiceState.loading() = InvoiceLoading;

  /// The invoice was issued successfully.
  const factory InvoiceState.success({required Invoice invoice}) =
      InvoiceSuccess;

  /// An error occurred while issuing the invoice.
  const factory InvoiceState.error({required String message}) = InvoiceError;
}
